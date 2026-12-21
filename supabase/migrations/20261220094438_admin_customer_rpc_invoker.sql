-- Keep the admin customer directory under caller privileges and RLS.
-- Private helpers reveal no role data to non-admin callers.

create or replace function private.is_customer_profile(p_user_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select
    (select private.is_admin())
    and not exists (
      select 1
      from private.user_roles r
      where r.user_id = p_user_id
        and r.role in ('owner', 'admin', 'operator', 'super_admin')
    );
$function$;

revoke all on function private.is_customer_profile(uuid)
  from public, anon;
grant execute on function private.is_customer_profile(uuid)
  to authenticated;

drop policy if exists "Admins can read all profiles" on public.profiles;
create policy "Admins can read customer profiles"
  on public.profiles
  for select
  to authenticated
  using ((select private.is_customer_profile(id)));

create or replace function public.admin_list_customers()
returns table (
  id uuid,
  display_name text,
  contact_email text,
  phone text,
  home_country text,
  created_at timestamptz
)
language sql
stable
security invoker
set search_path = ''
as $function$
  select
    p.id,
    p.display_name,
    p.contact_email,
    p.phone,
    p.home_country,
    p.created_at
  from public.profiles p
  where (select private.is_admin())
    and (select private.is_customer_profile(p.id))
  order by p.created_at desc;
$function$;

revoke all on function public.admin_list_customers()
  from public, anon;
grant execute on function public.admin_list_customers()
  to authenticated;
