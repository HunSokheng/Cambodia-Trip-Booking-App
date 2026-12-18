-- Allow each signed-in user to read only their own application role.
-- This keeps role discovery under RLS and does not expose private.user_roles
-- through the public PostgREST schema.

grant select (user_id, role) on private.user_roles to authenticated;

create policy "Users can read own role"
  on private.user_roles
  for select
  to authenticated
  using (user_id = (select auth.uid()));

create or replace function public.current_user_role()
returns text
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce(
    (
      select r.role
      from private.user_roles r
      where r.user_id = (select auth.uid())
      limit 1
    ),
    'traveller'
  );
$$;

revoke all on function public.current_user_role() from public, anon;
grant execute on function public.current_user_role() to authenticated;
