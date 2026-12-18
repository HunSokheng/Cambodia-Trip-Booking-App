#!/usr/bin/env bash
# Standalone PostgreSQL 17. No host mounts, credentials or network.
set -euo pipefail
{
cat <<'SQL'
create role anon;
create role authenticated;
create role service_role;
create schema auth;
create table auth.users(id uuid primary key);
create function auth.uid() returns uuid language sql as $$select current_setting('test.uid',true)::uuid$$;
grant usage on schema auth to authenticated,anon;
SQL
cat supabase/migrations/*.sql
cat <<'SQL'
insert into auth.users values ('00000000-0000-4000-8000-000000000001');
set role authenticated;
set test.uid='00000000-0000-4000-8000-000000000001';
select save_traveller('A','12345678','a@example.org','KH');
select save_traveller('B','12345678','a@example.org','KH');
do $$
begin
  if (select count(*) from profiles where display_name='B') <> 1
    or has_table_privilege('anon','public.profiles','SELECT')
    or has_table_privilege('authenticated','public.booking_requests','INSERT')
    or has_table_privilege('authenticated','public.destinations','TRUNCATE')
    or has_function_privilege('anon','public.cancel_trip_request(uuid)','EXECUTE')
  then raise exception 'Privilege or profile test failed'; end if;
end $$;
SQL
} | docker run --rm -i --network none --user postgres --tmpfs /tmp:rw,mode=1777 postgres:17-alpine sh -ec '
  initdb -D /tmp/db -A trust >/dev/null
  pg_ctl -D /tmp/db -o "-k /tmp -h localhost" -l /tmp/pg.log -w start
  psql -X -q -v ON_ERROR_STOP=1 -h /tmp -d postgres
'
