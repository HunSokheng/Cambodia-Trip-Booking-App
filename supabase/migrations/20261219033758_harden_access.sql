-- Proposed only. Apply together with the core schema after review.
revoke all on public.profiles, public.destinations, public.trips,
  public.booking_requests, public.favorites from public, anon, authenticated;
grant select on public.destinations, public.trips to anon, authenticated;
grant select on public.profiles, public.booking_requests, public.favorites to authenticated;
alter table public.profiles add column home_country text not null default ''
  check (length(home_country) <= 100), add column contact_email text not null default ''
  check (length(contact_email) <= 254);
grant insert(id, display_name, phone, contact_email, home_country),
  update(display_name, phone, contact_email, home_country) on public.profiles to authenticated;
grant insert(user_id, destination_id, trip_id), delete on public.favorites to authenticated;

alter policy "Published trips are public" on public.trips using
  (status = 'published' and exists (select from public.destinations d
    where d.id = destination_id and d.is_published));
alter policy "Users can add their own favorites" on public.favorites with check
  (user_id = (select auth.uid()) and
   (exists (select from public.trips t where t.id = trip_id)
    or exists (select from public.destinations d where d.id = destination_id)));
create index trips_destination_fk on public.trips(destination_id);
create index favorites_destination_fk on public.favorites(destination_id);
create index favorites_trip_fk on public.favorites(trip_id);

-- One open request per traveller, trip and date. A retry returns the original.
create unique index booking_open on public.booking_requests(user_id,trip_id,departure_date)
  where status = 'requested';

create function public.request_trip(p_trip text, p_date date, p_count integer,
  p_price numeric, p_name text, p_email text, p_phone text, p_notes text)
returns public.booking_requests language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  item public.trips;
  result public.booking_requests;
begin
  select t.* into item from public.trips t join public.destinations d on d.id=t.destination_id
    where t.id=p_trip and t.status='published' and d.is_published for share of t,d;
  if not found or uid is null or p_count not between 1 and item.max_group_size
    or p_date <= (now() at time zone 'Asia/Phnom_Penh')::date
    or not (extract(isodow from p_date)::int = any(item.departure_weekdays))
    or item.currency <> 'USD' or item.price_per_person <> trunc(item.price_per_person)
    or p_price is distinct from item.price_per_person or btrim(p_name)=''
    or p_email !~ '^[^[:space:]@]+@[^[:space:]@]+[.][^[:space:]@]+$'
    or p_phone !~ '^[+0-9 ()-]{7,32}$' or length(p_notes)>300 then
    raise exception 'Invalid booking request' using errcode='22023';
  end if;
  insert into public.booking_requests(user_id,trip_id,departure_date,travellers,
    unit_price_snapshot,currency,contact_full_name,contact_email,contact_phone,special_requests)
    values(uid,item.id,p_date,p_count,item.price_per_person,item.currency,
      btrim(p_name),p_email,p_phone,p_notes)
    on conflict (user_id,trip_id,departure_date) where status='requested' do nothing
    returning * into result;
  if not found then
    select * into strict result from public.booking_requests where user_id=uid and trip_id=p_trip
      and departure_date=p_date and status='requested' and travellers=p_count
      and unit_price_snapshot=p_price and contact_full_name=btrim(p_name)
      and contact_email=p_email and contact_phone=p_phone and special_requests=p_notes;
  end if;
  return result;
end $$;

create function public.cancel_trip_request(p_id uuid) returns public.booking_requests
language plpgsql security definer set search_path = '' as $$
declare result public.booking_requests;
begin
  update public.booking_requests set status='cancelled',updated_at=now()
    where id=p_id and user_id=auth.uid() and status='requested'
      and departure_date > (now() at time zone 'Asia/Phnom_Penh')::date
    returning * into strict result;
  return result;
end $$;
revoke all on function public.request_trip(text,date,integer,numeric,text,text,text,text),
  public.cancel_trip_request(uuid) from public, anon, authenticated;
grant execute on function public.request_trip(text,date,integer,numeric,text,text,text,text),
  public.cancel_trip_request(uuid) to authenticated;

create function public.save_traveller(p_name text,p_phone text,p_email text,p_country text)
returns void language sql security invoker set search_path = '' as $$
  insert into public.profiles(id,display_name,phone,contact_email,home_country)
  values(auth.uid(),p_name,p_phone,p_email,p_country)
  on conflict(id) do update set display_name=p_name,phone=p_phone,
    contact_email=p_email,home_country=p_country;
$$;
revoke all on function public.save_traveller(text,text,text,text) from public,anon;
grant execute on function public.save_traveller(text,text,text,text) to authenticated;
