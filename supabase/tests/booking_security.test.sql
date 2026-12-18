begin;
select plan(11);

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

select * from finish();
rollback;
