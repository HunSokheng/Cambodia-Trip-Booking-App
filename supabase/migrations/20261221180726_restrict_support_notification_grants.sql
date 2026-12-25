-- Remove inherited table-level grants on support and notification data.
-- Re-grant only the operations/columns required by the RLS-protected workflows.

revoke all on table public.support_tickets from public, anon, authenticated;
grant select, insert on table public.support_tickets to authenticated;
grant update (status, admin_reply, updated_at) on table public.support_tickets to authenticated;

revoke all on table public.notifications from public, anon, authenticated;
grant select on table public.notifications to authenticated;
grant update (read_at) on table public.notifications to authenticated;
