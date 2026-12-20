begin;
select plan(19);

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
  (select prosecdef from pg_proc where oid =
    'public.admin_review_payment(uuid,boolean,text)'::regprocedure),
  'administrator payment review uses a server-privileged function'
);

select * from finish();
rollback;
