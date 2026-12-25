-- Production booking controls: Owner/Admin RBAC and manual ABA KHQR verification.
-- This migration is additive. Apply only after migrations 001 and 002 are reviewed.

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated, service_role;

-- This platform-installed event trigger should execute only as a DDL hook,
-- never as a callable Data API function.
do $rls_revoke$
begin
  if to_regprocedure('public.rls_auto_enable()') is not null then
    execute 'revoke all on function public.rls_auto_enable() from public, anon, authenticated';
  end if;
end;
$rls_revoke$;

create table private.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('owner', 'admin')),
  granted_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
alter table private.user_roles enable row level security;
revoke all on private.user_roles from public, anon, authenticated;
grant all on private.user_roles to service_role;

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.user_roles r
    where r.user_id = (select auth.uid())
      and r.role in ('owner', 'admin')
  );
$$;
revoke all on function private.is_admin() from public, anon;
grant execute on function private.is_admin() to authenticated;

-- Keep the booking total consistent with the app's 5% rounded service fee.
alter table public.booking_requests
  add column total_amount_snapshot numeric(10,2) not null default 0,
  add column payment_method text,
  add column payment_reference text,
  add column payment_submitted_at timestamptz,
  add column payment_verified_at timestamptz,
  add column payment_verified_by uuid references auth.users(id) on delete set null,
  add column payment_review_note text not null default ''
    check (char_length(payment_review_note) <= 500);

alter table public.booking_requests
  drop constraint if exists booking_requests_payment_status_check,
  add constraint booking_requests_payment_status_check
    check (payment_status in ('unpaid', 'pending', 'verified', 'rejected')),
  add constraint booking_requests_payment_method_check
    check (payment_method is null or payment_method = 'aba_khqr'),
  add constraint booking_requests_payment_reference_check
    check (payment_reference is null or char_length(payment_reference) between 3 and 100);

create unique index booking_payment_reference_unique
  on public.booking_requests(payment_reference)
  where payment_reference is not null;

-- Correct the existing RPC: server-side price remains authoritative, empty
-- weekday arrays mean no weekday restriction, and NULL notes are normalized.
create or replace function private.request_trip_core(
  p_trip text,
  p_date date,
  p_count integer,
  p_price numeric,
  p_name text,
  p_email text,
  p_phone text,
  p_notes text
)
returns public.booking_requests
language plpgsql
security definer
set search_path = ''
as $request_trip_core$
declare
  uid uuid := auth.uid();
  item public.trips;
  result public.booking_requests;
  clean_notes text := coalesce(btrim(p_notes), '');
  clean_name text := coalesce(btrim(p_name), '');
  clean_email text := lower(coalesce(btrim(p_email), ''));
  clean_phone text := coalesce(btrim(p_phone), '');
  base_total numeric(10,2);
  fee_total numeric(10,2);
begin
  select t.* into item
  from public.trips t
  join public.destinations d on d.id = t.destination_id
  where t.id = p_trip
    and t.status = 'published'
    and d.is_published
  for share of t, d;

  if not found
    or uid is null
    or p_count is null
    or p_count not between 1 and item.max_group_size
    or p_date is null
    or p_date <= (now() at time zone 'Asia/Phnom_Penh')::date
    or (
      cardinality(item.departure_weekdays) > 0
      and not (extract(isodow from p_date)::int = any(item.departure_weekdays))
    )
    or item.currency <> 'USD'
    or item.price_per_person <> trunc(item.price_per_person)
    or p_price is distinct from item.price_per_person
    or clean_name = ''
    or clean_email !~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$'
    or clean_phone !~ '^[+0-9 ()-]{7,32}$'
    or char_length(clean_notes) > 300
  then
    raise exception 'Invalid booking request' using errcode = '22023';
  end if;

  base_total := item.price_per_person * p_count;
  fee_total := round(base_total * 0.05);

  insert into public.booking_requests (
    user_id, trip_id, departure_date, travellers,
    unit_price_snapshot, total_amount_snapshot, currency,
    contact_full_name, contact_email, contact_phone, special_requests
  )
  values (
    uid, item.id, p_date, p_count,
    item.price_per_person, base_total + fee_total, item.currency,
    clean_name, clean_email, clean_phone, clean_notes
  )
  on conflict (user_id, trip_id, departure_date) where status = 'requested'
  do nothing
  returning * into result;

  if not found then
    select * into strict result
    from public.booking_requests
    where user_id = uid
      and trip_id = p_trip
      and departure_date = p_date
      and status = 'requested'
      and travellers = p_count
      and unit_price_snapshot = item.price_per_person
      and contact_full_name = clean_name
      and contact_email = clean_email
      and contact_phone = clean_phone
      and special_requests = clean_notes;
  end if;

  return result;
end;
$request_trip_core$;

revoke all on function private.request_trip_core(text, date, integer, numeric, text, text, text, text)
  from public, anon;
grant execute on function private.request_trip_core(text, date, integer, numeric, text, text, text, text)
  to authenticated;

-- Keep the PostgREST entry point SECURITY INVOKER. The privileged core lives
-- in the non-exposed private schema and checks auth.uid() itself.
create or replace function public.request_trip(
  p_trip text, p_date date, p_count integer, p_price numeric,
  p_name text, p_email text, p_phone text, p_notes text
)
returns public.booking_requests
language sql
security invoker
set search_path = ''
as $request_trip_wrapper$
  select private.request_trip_core(
    p_trip, p_date, p_count, p_price, p_name, p_email, p_phone, p_notes
  );
$request_trip_wrapper$;
revoke all on function public.request_trip(text, date, integer, numeric, text, text, text, text)
  from public, anon;
grant execute on function public.request_trip(text, date, integer, numeric, text, text, text, text)
  to authenticated;

-- Cancellation uses the same private-core/public-invoker pattern.
create or replace function private.cancel_trip_request_core(p_id uuid)
returns public.booking_requests
language plpgsql
security definer
set search_path = ''
as $cancel_trip_core$
declare
  result public.booking_requests;
begin
  update public.booking_requests
  set status = 'cancelled', updated_at = now()
  where id = p_id
    and user_id = (select auth.uid())
    and status = 'requested'
    and departure_date > (now() at time zone 'Asia/Phnom_Penh')::date
  returning * into strict result;
  return result;
end;
$cancel_trip_core$;
revoke all on function private.cancel_trip_request_core(uuid) from public, anon;
grant execute on function private.cancel_trip_request_core(uuid) to authenticated;

create or replace function public.cancel_trip_request(p_id uuid)
returns public.booking_requests
language sql
security invoker
set search_path = ''
as $cancel_trip_wrapper$
  select private.cancel_trip_request_core(p_id);
$cancel_trip_wrapper$;
revoke all on function public.cancel_trip_request(uuid) from public, anon;
grant execute on function public.cancel_trip_request(uuid) to authenticated;

-- Users may submit only an ABA KHQR transaction reference for their own
-- requested booking. They cannot mark their own payment verified.
create policy "Users can submit payment for their own booking"
  on public.booking_requests
  for update
  to authenticated
  using (
    user_id = (select auth.uid())
    and status = 'requested'
    and payment_status in ('unpaid', 'rejected')
  )
  with check (
    user_id = (select auth.uid())
    and status = 'requested'
    and payment_status = 'pending'
    and payment_method = 'aba_khqr'
    and payment_reference is not null
  );

grant update (
  payment_method, payment_reference, payment_status, payment_submitted_at, updated_at
) on public.booking_requests to authenticated;

create or replace function public.submit_aba_payment(
  p_booking_id uuid,
  p_reference text
)
returns public.booking_requests
language plpgsql
security invoker
set search_path = ''
as $$
declare
  result public.booking_requests;
  clean_reference text := coalesce(btrim(p_reference), '');
begin
  if clean_reference !~ '^[A-Za-z0-9._/-]{3,100}$' then
    raise exception 'Invalid payment reference' using errcode = '22023';
  end if;

  update public.booking_requests
  set payment_method = 'aba_khqr',
      payment_reference = clean_reference,
      payment_status = 'pending',
      payment_submitted_at = now(),
      updated_at = now()
  where id = p_booking_id
    and user_id = (select auth.uid())
    and status = 'requested'
    and payment_status in ('unpaid', 'rejected')
  returning * into strict result;

  return result;
end;
$$;
revoke all on function public.submit_aba_payment(uuid, text) from public, anon;
grant execute on function public.submit_aba_payment(uuid, text) to authenticated;

-- Admins can review customer records and manage the public trip catalogue.
create policy "Admins can read all profiles"
  on public.profiles for select to authenticated
  using ((select private.is_admin()));

create policy "Admins can read all booking requests"
  on public.booking_requests for select to authenticated
  using ((select private.is_admin()));

create policy "Admins can review booking payments"
  on public.booking_requests for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));

create policy "Admins can read all destinations"
  on public.destinations for select to authenticated
  using ((select private.is_admin()));
create policy "Admins can insert destinations"
  on public.destinations for insert to authenticated
  with check ((select private.is_admin()));
create policy "Admins can update destinations"
  on public.destinations for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));
create policy "Admins can delete destinations"
  on public.destinations for delete to authenticated
  using ((select private.is_admin()));

create policy "Admins can read all trips"
  on public.trips for select to authenticated
  using ((select private.is_admin()));
create policy "Admins can insert trips"
  on public.trips for insert to authenticated
  with check ((select private.is_admin()));
create policy "Admins can update trips"
  on public.trips for update to authenticated
  using ((select private.is_admin()))
  with check ((select private.is_admin()));
create policy "Admins can delete trips"
  on public.trips for delete to authenticated
  using ((select private.is_admin()));

grant insert, update, delete on public.destinations, public.trips to authenticated;
grant update (
  status, payment_status, payment_verified_at, payment_verified_by,
  payment_review_note, updated_at
) on public.booking_requests to authenticated;

create or replace function public.admin_review_payment(
  p_booking_id uuid,
  p_approved boolean,
  p_note text default ''
)
returns public.booking_requests
language plpgsql
security invoker
set search_path = ''
as $$
declare
  result public.booking_requests;
  clean_note text := coalesce(btrim(p_note), '');
begin
  if not (select private.is_admin()) then
    raise exception 'Admin access required' using errcode = '42501';
  end if;
  if p_approved is null or char_length(clean_note) > 500 then
    raise exception 'Invalid payment review' using errcode = '22023';
  end if;

  update public.booking_requests
  set payment_status = case when p_approved then 'verified' else 'rejected' end,
      payment_verified_at = case when p_approved then now() else null end,
      payment_verified_by = case when p_approved then (select auth.uid()) else null end,
      payment_review_note = clean_note,
      updated_at = now()
  where id = p_booking_id
    and status = 'requested'
    and payment_status = 'pending'
  returning * into strict result;

  return result;
end;
$$;
revoke all on function public.admin_review_payment(uuid, boolean, text) from public, anon;
grant execute on function public.admin_review_payment(uuid, boolean, text) to authenticated;

comment on table private.user_roles is
  'Server-managed application roles. Only trusted service_role may change role assignments.';
comment on column public.booking_requests.payment_status is
  'unpaid until a user submits a payment reference; pending until an Owner/Admin verifies it in ABA Merchant App.';
comment on column public.booking_requests.total_amount_snapshot is
  'Booking total captured at request time, including the app 5% service fee rounded to a whole USD.';
