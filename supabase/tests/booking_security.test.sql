begin;
select plan(33);

select ok(
  (select relrowsecurity from pg_class where oid = 'public.booking_requests'::regclass),
  'booking_requests has row level security enabled'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'private.user_roles'::regclass),
  'private.user_roles has row level security enabled'
);
select ok(
  not has_table_privilege('anon', 'private.user_roles', 'select'),
  'anonymous users cannot read application roles'
);
select ok(
  not has_table_privilege('authenticated', 'private.user_roles', 'insert'),
  'signed-in users cannot grant themselves roles'
);
select ok(
  (
    select pg_get_constraintdef(oid) like '%operator%'
      and pg_get_constraintdef(oid) like '%super_admin%'
    from pg_constraint
    where conrelid = 'private.user_roles'::regclass
      and conname = 'user_roles_role_check'
  ),
  'role assignments accept the approved operator and super_admin identifiers'
);
select ok(
  position('super_admin' in pg_get_functiondef('private.is_admin()'::regprocedure)) > 0,
  'admin authorization helper recognizes the explicit super_admin role'
);
select ok(
  not has_function_privilege('anon', 'public.submit_aba_payment(uuid,text)', 'execute'),
  'anonymous users cannot submit payments'
);
select ok(
  not has_function_privilege('anon', 'public.admin_review_payment(uuid,boolean,text)', 'execute'),
  'anonymous users cannot review payments'
);
select ok(
  has_function_privilege('authenticated', 'public.submit_aba_payment(uuid,text)', 'execute'),
  'signed-in users can submit their payment reference'
);
select ok(
  has_function_privilege('authenticated', 'public.admin_review_payment(uuid,boolean,text)', 'execute'),
  'signed-in role can call admin RPC which enforces admin role'
);
select ok(
  not exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.prosecdef
      and has_function_privilege('anon', p.oid, 'execute')
  ),
  'anonymous users cannot execute public SECURITY DEFINER functions'
);
select ok(
  not (select prosecdef from pg_proc where oid =
    'public.request_trip(text,date,integer,numeric,text,text,text,text)'::regprocedure),
  'booking RPC is SECURITY INVOKER at the exposed API boundary'
);
select ok(
  not (select prosecdef from pg_proc where oid =
    'public.cancel_trip_request(uuid)'::regprocedure),
  'cancellation RPC is SECURITY INVOKER at the exposed API boundary'
);

select ok(
  has_column_privilege('authenticated', 'public.booking_requests', 'payment_status', 'UPDATE'),
  'customers retain the column privilege required to submit a payment reference'
);
select ok(
  not has_column_privilege('authenticated', 'public.booking_requests', 'status', 'UPDATE'),
  'customers cannot directly change booking status'
);
select ok(
  not has_column_privilege('authenticated', 'public.booking_requests', 'payment_verified_at', 'UPDATE'),
  'customers cannot write payment verification timestamps'
);
select ok(
  not has_column_privilege('authenticated', 'public.booking_requests', 'payment_verified_by', 'UPDATE'),
  'customers cannot write payment verifier identity'
);
select ok(
  not has_column_privilege('authenticated', 'public.booking_requests', 'payment_review_note', 'UPDATE'),
  'customers cannot write administrator payment review notes'
);
select ok(
  not (select prosecdef from pg_proc where oid =
    'public.admin_review_payment(uuid,boolean,text)'::regprocedure)
    and position('private.admin_review_payment_core' in
      pg_get_functiondef('public.admin_review_payment(uuid,boolean,text)'::regprocedure)) > 0,
  'public admin payment review RPC is SECURITY INVOKER and delegates to the private helper'
);
select ok(
  (select prosecdef from pg_proc where oid =
    'private.admin_review_payment_core(uuid,boolean,text)'::regprocedure)
    and has_function_privilege('authenticated',
      'private.admin_review_payment_core(uuid,boolean,text)', 'execute')
    and not has_function_privilege('anon',
      'private.admin_review_payment_core(uuid,boolean,text)', 'execute'),
  'private payment review helper is server-privileged and unavailable to anonymous users'
);


select ok(
  exists (
    select 1 from information_schema.triggers
    where event_object_schema = 'auth'
      and event_object_table = 'users'
      and trigger_name = 'on_auth_user_created'
  ),
  'new Auth users have an automatic profile creation trigger'
);
select ok(
  (select prosecdef from pg_proc where oid = 'private.handle_new_auth_user()'::regprocedure),
  'profile creation trigger uses a server-privileged function'
);
select ok(
  not has_function_privilege('anon', 'private.handle_new_auth_user()', 'execute')
    and not has_function_privilege('authenticated', 'private.handle_new_auth_user()', 'execute'),
  'clients cannot directly execute the profile trigger function'
);
select lives_ok(
  $profile_test$
    insert into auth.users (
      id, aud, role, email, encrypted_password, raw_user_meta_data
    ) values (
      'f0000000-0000-4000-8000-000000000001',
      'authenticated',
      'authenticated',
      'profile-trigger-test@example.invalid',
      '',
      '{"full_name":"Profile Trigger Test"}'::jsonb
    )
  $profile_test$,
  'creating an Auth user succeeds and fires the profile trigger'
);
select is(
  (select display_name from public.profiles where id = 'f0000000-0000-4000-8000-000000000001'),
  'Profile Trigger Test',
  'profile trigger copies the new user''s display name'
);
select is(
  (select contact_email from public.profiles where id = 'f0000000-0000-4000-8000-000000000001'),
  'profile-trigger-test@example.invalid',
  'profile trigger copies the new user''s email'
);
select ok(
  not (select prosecdef from pg_proc where oid = 'public.admin_list_customers()'::regprocedure),
  'admin customer directory runs with caller privileges and RLS'
);
select ok(
  not has_function_privilege('anon', 'public.admin_list_customers()', 'execute'),
  'anonymous users cannot read the admin customer directory'
);
select ok(
  has_function_privilege('authenticated', 'public.admin_list_customers()', 'execute'),
  'authenticated callers may invoke the RPC which enforces the admin role'
);
select ok(
  position('private.is_admin' in pg_get_functiondef('public.admin_list_customers()'::regprocedure)) > 0,
  'admin customer directory checks the caller''s server-side admin role'
);
select ok(
  position('private.is_customer_profile' in pg_get_functiondef('public.admin_list_customers()'::regprocedure)) > 0,
  'admin customer directory excludes elevated accounts'
);
select ok(
  (select prosecdef from pg_proc where oid = 'private.is_customer_profile(uuid)'::regprocedure),
  'private customer-profile filter uses a protected role-checking helper'
);
select ok(
  not has_function_privilege('anon', 'private.is_customer_profile(uuid)', 'execute'),
  'anonymous users cannot execute the private customer-profile helper'
);

select * from finish();
rollback;
