// Disposable PGlite only. Run from repository root with @electric-sql/pglite installed.
import { PGlite } from '@electric-sql/pglite';
import { readFileSync, readdirSync } from 'node:fs';
import assert from 'node:assert/strict';
const db = new PGlite();
const a='00000000-0000-4000-8000-000000000001';
const b='00000000-0000-4000-8000-000000000002';
await db.exec(`create role anon; create role authenticated; create role service_role;
create schema auth; grant usage on schema auth to authenticated,anon;
create table auth.users(id uuid primary key);
insert into auth.users values ('${a}'),('${b}');
create function auth.uid() returns uuid language sql as 'select current_setting(''test.uid'',true)::uuid';`);
for (const file of readdirSync('supabase/migrations').filter(f=>f.endsWith('.sql')).sort())
  await db.exec(readFileSync('supabase/migrations/'+file,'utf8'));
await db.exec(`insert into public.destinations(id,name,province,category,is_published)
 values ('d','D','P','city',true),('h','H','P','city',false);
 insert into public.trips(id,destination_id,title,duration_days,price_per_person,max_group_size,status,departure_weekdays)
 values ('t','d','T',1,10,2,'published','{1,2,3,4,5,6,7}'),('s','h','S',1,10,2,'published','{}');
 set role anon;`);
const rows=async sql=>(await db.query(sql)).rows;
const request="select * from public.request_trip('t',current_date+3,2,10,'Test','a@example.org','12345678','')";
assert.deepEqual(await rows('select id from trips'),[{id:'t'}]);
await assert.rejects(rows(request),/permission denied/);
await assert.rejects(rows('select * from profiles'),/permission denied/);
await db.exec(`set role authenticated; set test.uid='${a}';
 select save_traveller('A','12345678','a@example.org','KH'); select save_traveller('B','12345678','a@example.org','KH');
 insert into favorites(user_id,trip_id) values ('${a}','t');`);
await assert.rejects(rows("insert into booking_requests default values"),/permission denied/);
await assert.rejects(rows(request.replace('2,10','2,1')),/Invalid booking/);
await assert.rejects(rows(request.replace('2,10','3,10')),/Invalid booking/);
const [booking]=await rows(request);
assert.equal(booking.status,'requested');
assert.equal((await rows(request))[0].id,booking.id);
const cancel="select * from cancel_trip_request('"+booking.id+"')";
await db.exec(`set test.uid='${b}'`);
for(const table of ['profiles','favorites','booking_requests'])
  assert.deepEqual(await rows('select * from '+table),[]);
await assert.rejects(rows(cancel),/no rows/);
await db.exec(`set test.uid='${a}'`);
assert.equal((await rows(cancel))[0].status,'cancelled');
await db.close();
console.log('Isolated RLS and booking checks passed');
