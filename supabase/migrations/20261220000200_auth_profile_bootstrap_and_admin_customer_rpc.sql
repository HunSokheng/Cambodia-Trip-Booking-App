-- Keep the public profile directory synchronized with Supabase Auth.
-- Profile creation is server-side and does not grant or modify application roles.

create or replace function private.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  insert into public.profiles (id, display_name, contact_email)
  values (
    new.id,
    left(btrim(coalesce(new.raw_user_meta_data ->> 'full_name', '')), 120),
    left(coalesce(new.email, ''), 254)
  )
  on conflict (id) do update
  set
    display_name = case
      when public.profiles.display_name = '' then excluded.display_name
      else public.profiles.display_name
    end,
    contact_email = case
      when public.profiles.contact_email = '' then excluded.contact_email
      else public.profiles.contact_email
    end,
    updated_at = now();

  return new;
end;
$function$;

revoke all on function private.handle_new_auth_user()
  from public, anon, authenticated;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_auth_user();

-- Backfill profiles for accounts created before the trigger existed.
-- Existing non-empty profile values are preserved.
insert into public.profiles (id, display_name, contact_email)
select
  u.id,
  left(btrim(coalesce(u.raw_user_meta_data ->> 'full_name', '')), 120),
  left(coalesce(u.email, ''), 254)
from auth.users u
on conflict (id) do update
set
  display_name = case
    when public.profiles.display_name = '' then excluded.display_name
    else public.profiles.display_name
  end,
  contact_email = case
    when public.profiles.contact_email = '' then excluded.contact_email
    else public.profiles.contact_email
  end,
  updated_at = now();

-- Expose a role-checked customer directory instead of reading every profile.
-- Admin and operator accounts are not listed as customers.
create or replace function public.admin_list_customers()
returns table (
  id uuid,
  display_name text,
  contact_email text,
  phone text,
  home_country text,
  created_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if not (select private.is_admin()) then
    raise exception 'Admin access required' using errcode = '42501';
  end if;

  return query
  select
    p.id,
    p.display_name,
    p.contact_email,
    p.phone,
    p.home_country,
    p.created_at
  from public.profiles p
  where not exists (
    select 1
    from private.user_roles r
    where r.user_id = p.id
      and r.role in ('owner', 'admin', 'operator', 'super_admin')
  )
  order by p.created_at desc;
end;
$function$;

revoke all on function public.admin_list_customers()
  from public, anon;
grant execute on function public.admin_list_customers()
  to authenticated;
