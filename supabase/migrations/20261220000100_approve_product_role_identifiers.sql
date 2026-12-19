-- Add the owner-approved product role identifiers without changing
-- existing assignments or granting new permissions to the Operator role.
-- Legacy "owner" assignments remain valid and are normalized to "super_admin"
-- by the Angular compatibility layer until an audited role migration is planned.

alter table private.user_roles
  drop constraint user_roles_role_check,
  add constraint user_roles_role_check
    check (role in ('owner', 'admin', 'operator', 'super_admin'));

comment on constraint user_roles_role_check on private.user_roles is
  'Approved elevated role identifiers. Operator remains least-privilege until assignment-scoped RLS is implemented.';

create or replace function private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1
    from private.user_roles r
    where r.user_id = (select auth.uid())
      and r.role in ('owner', 'admin', 'super_admin')
  );
$function$;

revoke all on function private.is_admin() from public, anon;
grant execute on function private.is_admin() to authenticated;
