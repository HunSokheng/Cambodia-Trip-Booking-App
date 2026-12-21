-- Customer support tickets and in-app notifications.
-- This migration is staged for review; do not apply to production without release approval.

create or replace function private.is_support_staff()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.user_roles as role_row
    where role_row.user_id = (select auth.uid())
      and role_row.role in ('owner', 'admin', 'operator', 'super_admin')
  );
$$;

revoke all on function private.is_support_staff() from public, anon;
grant execute on function private.is_support_staff() to authenticated;

create table public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  subject text not null check (char_length(subject) between 5 and 160),
  message text not null check (char_length(message) between 10 and 5000),
  status text not null default 'open'
    check (status = any (array['open'::text, 'in_progress'::text, 'resolved'::text])),
  admin_reply text not null default '' check (char_length(admin_reply) <= 4000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index support_tickets_user_created_idx
  on public.support_tickets (user_id, created_at desc);
create index support_tickets_status_created_idx
  on public.support_tickets (status, created_at desc);

alter table public.support_tickets enable row level security;

grant select, insert on public.support_tickets to authenticated;
grant update (status, admin_reply, updated_at) on public.support_tickets to authenticated;

create policy support_tickets_read_owner_or_staff
  on public.support_tickets
  for select
  to authenticated
  using ((select auth.uid()) = user_id or (select private.is_support_staff()));

create policy support_tickets_create_owner
  on public.support_tickets
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy support_tickets_update_staff
  on public.support_tickets
  for update
  to authenticated
  using ((select private.is_support_staff()))
  with check ((select private.is_support_staff()));

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  notification_type text not null
    check (notification_type = any (array['booking'::text, 'payment'::text, 'support'::text])),
  title text not null check (char_length(title) between 1 and 160),
  message text not null check (char_length(message) between 1 and 1000),
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index notifications_user_created_idx
  on public.notifications (user_id, created_at desc);

alter table public.notifications enable row level security;
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;

create policy notifications_read_owner
  on public.notifications
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy notifications_mark_read_owner
  on public.notifications
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create or replace function private.notify_booking_activity()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.notifications (user_id, notification_type, title, message)
    values (
      new.user_id,
      'booking',
      'Booking request received',
      'Your booking request for trip ' || new.trip_id || ' has been received.'
    );
    return new;
  end if;

  if old.status is distinct from new.status then
    insert into public.notifications (user_id, notification_type, title, message)
    values (
      new.user_id,
      'booking',
      'Booking status updated',
      'Your booking request is now ' || new.status || '.'
    );
  end if;

  if old.payment_status is distinct from new.payment_status then
    insert into public.notifications (user_id, notification_type, title, message)
    values (
      new.user_id,
      'payment',
      'Payment status updated',
      'Your payment status is now ' || new.payment_status || '.'
    );
  end if;

  return new;
end;
$$;

revoke all on function private.notify_booking_activity() from public, anon, authenticated;

create trigger booking_notifications_after_write
  after insert or update of status, payment_status
  on public.booking_requests
  for each row
  execute function private.notify_booking_activity();

create or replace function private.notify_support_reply()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.admin_reply is distinct from old.admin_reply and char_length(trim(new.admin_reply)) > 0 then
    insert into public.notifications (user_id, notification_type, title, message)
    values (
      new.user_id,
      'support',
      'Support replied to your request',
      left(new.admin_reply, 1000)
    );
  end if;
  return new;
end;
$$;

revoke all on function private.notify_support_reply() from public, anon, authenticated;

create trigger support_reply_notification
  after update of admin_reply
  on public.support_tickets
  for each row
  execute function private.notify_support_reply();
