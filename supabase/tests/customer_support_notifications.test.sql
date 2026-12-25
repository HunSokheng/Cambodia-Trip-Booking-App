begin;
select plan(14);

select ok(
  (select relrowsecurity from pg_class where oid = 'public.support_tickets'::regclass),
  'support_tickets has row level security enabled'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.notifications'::regclass),
  'notifications has row level security enabled'
);
select ok(
  has_function_privilege('authenticated', 'private.is_support_staff()', 'execute')
    and not has_function_privilege('anon', 'private.is_support_staff()', 'execute'),
  'only authenticated callers can invoke the private support-role predicate'
);
select ok(
  has_table_privilege('authenticated', 'public.support_tickets', 'select')
    and has_table_privilege('authenticated', 'public.support_tickets', 'insert'),
  'customers can read and create support tickets subject to RLS'
);
select ok(
  not has_table_privilege('authenticated', 'public.support_tickets', 'delete'),
  'customers and staff cannot delete support ticket records through the API'
);
select ok(
  has_column_privilege('authenticated', 'public.support_tickets', 'status', 'update')
    and has_column_privilege('authenticated', 'public.support_tickets', 'admin_reply', 'update')
    and not has_column_privilege('authenticated', 'public.support_tickets', 'user_id', 'update')
    and not has_column_privilege('authenticated', 'public.support_tickets', 'message', 'update'),
  'staff update grants are limited to status and admin reply fields'
);
select ok(
  has_table_privilege('authenticated', 'public.notifications', 'select')
    and has_column_privilege('authenticated', 'public.notifications', 'read_at', 'update')
    and not has_table_privilege('authenticated', 'public.notifications', 'insert'),
  'customers can read and mark their own notifications but cannot forge them'
);
select ok(
  exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'support_tickets'
      and policyname = 'support_tickets_read_owner_or_staff'
  ),
  'support ticket reads are restricted to owner or support staff'
);
select ok(
  exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'support_tickets'
      and policyname = 'support_tickets_create_owner'
  ),
  'support ticket creation requires the authenticated owner id'
);
select ok(
  exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'support_tickets'
      and policyname = 'support_tickets_update_staff'
  ),
  'only support staff can update ticket status and replies'
);
select ok(
  exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'notifications'
      and policyname = 'notifications_read_owner'
  ),
  'notifications are visible only to their owner'
);
select ok(
  exists (
    select 1 from pg_policies
    where schemaname = 'public'
      and tablename = 'notifications'
      and policyname = 'notifications_mark_read_owner'
  ),
  'notification read state is writable only by its owner'
);
select ok(
  exists (
    select 1 from information_schema.triggers
    where event_object_schema = 'public'
      and event_object_table = 'booking_requests'
      and trigger_name = 'booking_notifications_after_write'
  ),
  'booking and payment changes emit customer notifications'
);
select ok(
  exists (
    select 1 from information_schema.triggers
    where event_object_schema = 'public'
      and event_object_table = 'support_tickets'
      and trigger_name = 'support_reply_notification'
  ),
  'support replies emit customer notifications'
);

select * from finish();
rollback;
