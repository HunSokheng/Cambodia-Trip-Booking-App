import test from 'node:test';
import assert from 'node:assert/strict';
process.env.SUPABASE_URL='https://test.supabase.co';
process.env.SUPABASE_PUBLISHABLE_KEY='sb_publishable_test';
process.env.WEB_ORIGIN='https://app.example.org';
process.env.WEB_ORIGINS='https://cambodia-trip-booking.pages.dev,https://cambodia-trip-booking-staging-web.onrender.com';
process.env.SUPABASE_SERVICE_ROLE_KEY='service-role-fixture';
const {api}=await import('./server.mjs');
test('API boundaries, root response, query strings, and authentication forwarding',async t=>{
  const calls=[];
  const server=api(async (url,options)=>{
    calls.push({url,options});
    if(url.pathname.includes('token')) return Response.json({access_token:'a.b.c',refresh_token:'refresh-token-fixture'});
    if(url.pathname.includes('destinations')) return new Response('sensitive',{status:500});
    return Response.json([]);
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const get=(path,options)=>fetch('http://127.0.0.1:'+server.address().port+path,options);
  const root=await get('/');
  assert.equal(root.status,200);
  assert.deepEqual(await root.json(),{service:'Cambodia Trip Booking API',status:'online',health:'/health/live'});
  assert.equal((await get('/unknown')).status,404);
  assert.equal((await get('/v1/bookings')).status,401);
  assert.equal((await get('/v1/trips?select=*')).status,200);
  assert.equal((await get('/v1/trips/')).status,200);
  assert.equal(calls.length,2);
  assert.equal((await get('/v1/trips',{headers:{origin:'https://wrong.example'}})).status,403);
  assert.equal(calls.length,2);
  const ready=await get('/health/ready');
  assert.equal(ready.status,200);
  assert.equal(ready.headers.get('cache-control'),'no-store');
  assert.equal((await get('/v1/destinations')).status,503);
  const login=await get('/v1/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({email:'test@example.org',password:'fixture'})});
  assert.deepEqual(await login.json(),{access_token:'a.b.c',refresh_token:'refresh-token-fixture'});
  await get('/v1/bookings',{headers:{Authorization:'Bearer a.b.c'}});
  assert.equal(calls.at(-1).options.headers.Authorization,'Bearer a.b.c');
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/booking_requests');
});

test('CORS allows configured Cloudflare and staging web origins and rejects lookalikes',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return Response.json([]);
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=origin=>fetch('http://127.0.0.1:'+server.address().port+'/v1/destinations',{
    headers:{origin},
  });
  for (const origin of [
    'https://cambodia-trip-booking.pages.dev',
    'https://cambodia-trip-booking-staging-web.onrender.com',
    'https://app.example.org',
  ]) {
    const response=await send(origin);
    assert.equal(response.status,200);
    assert.equal(response.headers.get('access-control-allow-origin'),origin);
  }
  const denied=await send('https://cambodia-trip-booking.pages.dev.attacker.example');
  assert.equal(denied.status,403);
  assert.equal(denied.headers.get('access-control-allow-origin'),null);
  assert.equal(calls.length,3);
});

test('profile reads are scoped to the signed-in user',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return Response.json([{id:'11111111-1111-4111-8111-111111111111'}]);
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  const userId='11111111-1111-4111-8111-111111111111';
  const payload=Buffer.from(JSON.stringify({sub:userId})).toString('base64url');
  const token='header.'+payload+'.signature';
  const response=await send('/v1/profile',{headers:{authorization:'Bearer '+token}});
  assert.equal(response.status,200);
  assert.equal(calls.length,1);
  assert.equal(calls[0].url.pathname,'/rest/v1/profiles');
  assert.equal(calls[0].url.searchParams.get('id'),'eq.'+userId);
  assert.equal(calls[0].url.searchParams.get('select'),'display_name,phone,contact_email,home_country');

  const invalidPayload=Buffer.from(JSON.stringify({role:'authenticated'})).toString('base64url');
  const invalid=await send('/v1/profile',{headers:{authorization:'Bearer header.'+invalidPayload+'.signature'}});
  assert.equal(invalid.status,401);
  assert.equal(calls.length,1);
});

test('only expected origins and signed-in requests reach write routes',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return new Response(null,{status:204});
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params)=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  const headers={origin:process.env.WEB_ORIGIN,'content-type':'application/json'};
  const preflight=await send('/v1/profile',{method:'OPTIONS',headers});
  assert.equal(preflight.headers.get('access-control-allow-origin'),headers.origin);
  assert.equal((await send('/v1/bookings',{method:'POST',headers,body:'{}'})).status,401);
  headers.authorization='Bearer a.b.c';
  assert.equal((await send('/v1/profile',{method:'POST',headers,body:'{'})).status,400);
  assert.equal(calls.length,0);
  assert.equal((await send('/v1/profile',{method:'POST',headers,body:'{}'})).status,204);
  assert.equal(calls[0].url.pathname,'/rest/v1/rpc/save_traveller');
  assert.equal(calls[0].options.redirect,'error');
});


test('booking payment and admin endpoints require a bearer token and call fixed RPCs',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    if(url.pathname.endsWith('/booking_requests')) return Response.json([]);
    return Response.json({id:'booking-1',payment_status:'pending'});
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  assert.equal((await send('/v1/admin/bookings')).status,401);
  assert.equal((await send('/v1/bookings/payment',{method:'POST',headers:{'content-type':'application/json'},body:'{}'})).status,401);
  const headers={authorization:'Bearer a.b.c','content-type':'application/json'};
  assert.equal((await send('/v1/bookings/payment',{method:'POST',headers,body:JSON.stringify({p_booking_id:'booking-1',p_reference:'ABA-123456'})})).status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/rpc/submit_aba_payment');
  assert.deepEqual(JSON.parse(calls.at(-1).options.body),{p_booking_id:'booking-1',p_reference:'ABA-123456'});
  assert.equal((await send('/v1/admin/bookings')).status,401);
  assert.equal((await send('/v1/admin/bookings',{headers})).status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/booking_requests');
  assert.equal((await send('/v1/admin/bookings/payment',{method:'POST',headers,body:JSON.stringify({p_booking_id:'booking-1',p_approved:true,p_note:''})})).status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/rpc/admin_review_payment');
});


test('registration, refresh and logout use Supabase Auth with safe payloads',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    if(url.pathname.endsWith('/signup')) return Response.json({access_token:'new.access.token',refresh_token:'new-refresh-token'});
    if(url.pathname.endsWith('/logout')) return new Response(null,{status:204});
    return Response.json({access_token:'refreshed.access.token',refresh_token:'rotated-refresh-token'});
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  const headers={'content-type':'application/json'};
  const registration=await send('/v1/register',{method:'POST',headers,body:JSON.stringify({email:'new@example.org',password:'long-secret',fullName:'New Traveller'})});
  assert.equal(registration.status,200);
  assert.equal(calls.at(-1).url.pathname,'/auth/v1/signup');
  assert.equal(calls.at(-1).url.searchParams.get('redirect_to'),'https://app.example.org/auth/sign-in');
  assert.deepEqual(JSON.parse(calls.at(-1).options.body),{email:'new@example.org',password:'long-secret',data:{full_name:'New Traveller'}});
  const refresh=await send('/v1/refresh',{method:'POST',headers,body:JSON.stringify({refresh_token:'a-refresh-token-that-is-long-enough'})});
  assert.equal(refresh.status,200);
  assert.equal(calls.at(-1).url.pathname,'/auth/v1/token');
  assert.equal(calls.at(-1).url.searchParams.get('grant_type'),'refresh_token');
  const logout=await send('/v1/logout',{method:'POST',headers:{authorization:'Bearer a.b.c'}});
  assert.equal(logout.status,204);
  assert.equal(calls.at(-1).url.pathname,'/auth/v1/logout');
  assert.equal(calls.at(-1).options.headers.Authorization,'Bearer a.b.c');
});


test('current-user role endpoint requires a bearer token and returns the RLS-scoped role',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return Response.json('owner');
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  assert.equal((await send('/v1/me/role')).status,401);
  assert.equal(calls.length,0);
  const response=await send('/v1/me/role',{headers:{authorization:'Bearer a.b.c'}});
  assert.equal(response.status,200);
  assert.equal(await response.json(),'owner');
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/rpc/current_user_role');
  assert.equal(calls.at(-1).options.headers.Authorization,'Bearer a.b.c');
});


test('admin catalogue CRUD requires authentication and uses fixed PostgREST paths',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    const row={id:options.method==='POST'?'koh_rong':'angkor_wat'};
    return Response.json([row],{status:options.method==='POST'?201:200});
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  const headers={authorization:'Bearer a.b.c','content-type':'application/json'};

  assert.equal((await send('/v1/admin/destinations')).status,401);
  assert.equal((await send('/v1/admin/destinations',{method:'POST',headers:{'content-type':'application/json'},body:'{}'})).status,401);
  assert.equal((await send('/v1/admin/trips/sample_trip',{method:'DELETE'})).status,401);
  assert.equal((await send('/v1/admin/destinations/angkor_wat',{method:'PATCH',headers,body:'{}'})).status,400);
  assert.equal(calls.length,0);

  const list=await send('/v1/admin/destinations',{headers:{authorization:headers.authorization}});
  assert.equal(list.status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/destinations');
  assert.equal(calls.at(-1).options.headers.Authorization,headers.authorization);

  const destination={
    id:'koh_rong',
    name:'Koh Rong',
    province:'Preah Sihanouk',
    category:'beaches',
    is_published:false,
  };
  const created=await send('/v1/admin/destinations',{
    method:'POST',headers,body:JSON.stringify(destination),
  });
  assert.equal(created.status,201);
  assert.deepEqual(JSON.parse(calls.at(-1).options.body),destination);
  assert.equal(calls.at(-1).options.headers.Prefer,'return=representation');
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/destinations');

  const tripPayload={
    id:'sample_trip',
    destination_id:'angkor_wat',
    title:'Sample Angkor trip',
    price_per_person:99,
    currency:'USD',
    duration_days:1,
    max_group_size:10,
    departure_weekdays:[1,3,5],
    itinerary:[{time:'08:00',title:'Temple visit',detail:'Guided tour'}],
    status:'draft',
  };
  const createdTrip=await send('/v1/admin/trips',{
    method:'POST',headers,body:JSON.stringify(tripPayload),
  });
  assert.equal(createdTrip.status,201);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/trips');
  assert.deepEqual(JSON.parse(calls.at(-1).options.body),tripPayload);

  const updated=await send('/v1/admin/destinations/koh_rong',{
    method:'PATCH',headers,body:JSON.stringify({name:'Koh Rong Island'}),
  });
  assert.equal(updated.status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/destinations');
  assert.equal(calls.at(-1).url.searchParams.get('id'),'eq.koh_rong');
  assert.equal(JSON.parse(calls.at(-1).options.body).name,'Koh Rong Island');
  assert.ok(JSON.parse(calls.at(-1).options.body).updated_at);
  assert.equal(calls.at(-1).options.headers.Prefer,'return=representation');

  const deleted=await send('/v1/admin/trips/sample_trip',{
    method:'DELETE',headers,
  });
  assert.equal(deleted.status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/trips');
  assert.equal(calls.at(-1).url.searchParams.get('id'),'eq.sample_trip');
  assert.equal(calls.at(-1).options.headers.Prefer,'return=representation');
});

test('admin catalogue payload validation rejects unsafe fields and invalid values before upstream',async t=>{
  let calls=0;
  const server=api(async()=>{
    calls++;
    return Response.json([]);
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,body)=>fetch('http://127.0.0.1:'+server.address().port+path,{
    method:'POST',
    headers:{authorization:'Bearer a.b.c','content-type':'application/json'},
    body:JSON.stringify(body),
  });
  assert.equal((await send('/v1/admin/destinations',{
    id:'Not-A-Slug',name:'Invalid',province:'Test',category:'beaches',
  })).status,400);
  assert.equal((await send('/v1/admin/destinations',{
    id:'valid_slug',name:'Invalid',province:'Test',category:'unknown',
  })).status,400);
  assert.equal((await send('/v1/admin/destinations',{
    id:'valid_slug',name:'Valid',province:'Test',category:'beaches',
    is_published:true,service_role:'forbidden',
  })).status,400);
  assert.equal((await send('/v1/admin/trips',{
    id:'valid_trip',destination_id:'angkor_wat',title:'Trip',
    price_per_person:-1,duration_days:1,max_group_size:5,
  })).status,400);
  assert.equal((await send('/v1/admin/trips',{
    id:'valid_trip',destination_id:'angkor_wat',title:'Trip',
    price_per_person:10.5,duration_days:1,max_group_size:5,
  })).status,400);
  assert.equal((await send('/v1/admin/trips',{
    id:'valid_trip',destination_id:'angkor_wat',title:'Trip',
    price_per_person:10,currency:'KHR',duration_days:1,max_group_size:5,
  })).status,400);
  assert.equal((await send('/v1/admin/trips',{
    id:'valid_trip',destination_id:'angkor_wat',title:'Trip',
    price_per_person:10,duration_days:1,max_group_size:5,status:'live',
  })).status,400);
  assert.equal(calls,0);
});

test('admin catalogue CORS preflight permits only declared CRUD verbs',async t=>{
  const server=api(async()=>Response.json([]));
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const response=await fetch('http://127.0.0.1:'+server.address().port+'/v1/admin/trips',{
    method:'OPTIONS',
    headers:{origin:process.env.WEB_ORIGIN},
  });
  assert.equal(response.status,204);
  assert.equal(response.headers.get('access-control-allow-methods'),'GET, POST, PATCH, DELETE, HEAD, OPTIONS');
});


test('password recovery uses the configured web origin and never requires a bearer token',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return Response.json({});
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const response=await fetch('http://127.0.0.1:'+server.address().port+'/v1/password/recovery',{
    method:'POST',
    headers:{'content-type':'application/json'},
    body:JSON.stringify({email:'customer@example.org'}),
  });
  assert.equal(response.status,200);
  assert.equal(calls.length,1);
  assert.equal(calls[0].url.pathname,'/auth/v1/recover');
  assert.equal(calls[0].url.searchParams.get('redirect_to'),'https://app.example.org/auth/reset-password');
  assert.deepEqual(JSON.parse(calls[0].options.body),{email:'customer@example.org'});
  assert.equal(calls[0].options.method,'POST');
});

test('password update requires an authenticated session and uses Supabase Auth user update',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return Response.json({id:'user-fixture'});
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(params)=>fetch('http://127.0.0.1:'+server.address().port+'/v1/password/update',params);
  const body=JSON.stringify({password:'new-strong-password'});
  assert.equal((await send({method:'POST',headers:{'content-type':'application/json'},body})).status,401);
  assert.equal(calls.length,0);
  const response=await send({
    method:'POST',
    headers:{authorization:'Bearer a.b.c','content-type':'application/json'},
    body,
  });
  assert.equal(response.status,200);
  assert.equal(calls.length,1);
  assert.equal(calls[0].url.pathname,'/auth/v1/user');
  assert.equal(calls[0].options.method,'PUT');
  assert.deepEqual(JSON.parse(calls[0].options.body),{password:'new-strong-password'});
  assert.equal(calls[0].options.headers.Authorization,'Bearer a.b.c');
});


test('customer favorites require authentication, enforce one target, and rely on Supabase RLS for ownership',async t=>{
  const calls=[];
  const userId='11111111-1111-4111-8111-111111111111';
  const payload=Buffer.from(JSON.stringify({sub:userId})).toString('base64url');
  const token='header.'+payload+'.signature';
  const server=api(async(url,options)=>{
    calls.push({url,options});
    if(options.method==='POST') return Response.json([{id:'favorite-1',trip_id:'angkor_temple',user_id:userId}],{status:201});
    if(options.method==='DELETE') return Response.json([{id:'favorite-1'}]);
    return Response.json([{id:'favorite-1',trip_id:'angkor_temple',trips:{id:'angkor_temple',title:'Angkor Temple'}}]);
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  assert.equal((await send('/v1/favorites')).status,401);
  assert.equal((await send('/v1/favorites',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({trip_id:'angkor_temple'})})).status,401);
  assert.equal((await send('/v1/favorites/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',{method:'DELETE'})).status,401);
  assert.equal(calls.length,0);

  const headers={authorization:'Bearer '+token,'content-type':'application/json'};
  const listed=await send('/v1/favorites',{headers:{authorization:headers.authorization}});
  assert.equal(listed.status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/favorites');
  assert.equal(calls.at(-1).url.searchParams.get('order'),'created_at.desc');
  assert.ok(calls.at(-1).url.searchParams.get('select').includes('trips(id,title,destination_id,image_asset)'));
  assert.equal(calls.at(-1).options.headers.Authorization,headers.authorization);

  const created=await send('/v1/favorites',{method:'POST',headers,body:JSON.stringify({trip_id:'angkor_temple'})});
  assert.equal(created.status,201);
  assert.deepEqual(JSON.parse(calls.at(-1).options.body),{trip_id:'angkor_temple',user_id:userId});
  assert.equal(calls.at(-1).options.headers.Prefer,'return=representation');

  assert.equal((await send('/v1/favorites',{method:'POST',headers,body:JSON.stringify({trip_id:'angkor_temple',destination_id:'koh_rong'})})).status,400);
  assert.equal((await send('/v1/favorites',{method:'POST',headers,body:JSON.stringify({trip_id:'angkor_temple',user_id:'22222222-2222-4222-8222-222222222222'})})).status,400);
  assert.equal((await send('/v1/favorites',{method:'POST',headers,body:JSON.stringify({trip_id:'Invalid Slug'})})).status,400);

  const deleted=await send('/v1/favorites/aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',{method:'DELETE',headers:{authorization:headers.authorization}});
  assert.equal(deleted.status,200);
  assert.equal(calls.at(-1).url.pathname,'/rest/v1/favorites');
  assert.equal(calls.at(-1).url.searchParams.get('id'),'eq.aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa');
  assert.equal(calls.at(-1).options.headers.Prefer,'return=representation');
});


test('admin customer directory requires a bearer token and relies on profile RLS for row visibility',async t=>{
  const calls=[];
  const server=api(async(url,options)=>{
    calls.push({url,options});
    return Response.json([{
      id:'11111111-1111-4111-8111-111111111111',
      display_name:'Customer One',
      contact_email:'customer@example.com',
      phone:'+855 123 4567',
      home_country:'Cambodia',
      created_at:'2026-12-20T00:00:00.000Z'
    }]);
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const send=(path,params={})=>fetch('http://127.0.0.1:'+server.address().port+path,params);
  assert.equal((await send('/v1/admin/customers')).status,401);
  assert.equal(calls.length,0);

  const token='header.'+Buffer.from(JSON.stringify({sub:'11111111-1111-4111-8111-111111111111'})).toString('base64url')+'.signature';
  const response=await send('/v1/admin/customers',{headers:{authorization:'Bearer '+token}});
  assert.equal(response.status,200);
  const rows=await response.json();
  assert.equal(rows.length,1);
  assert.equal(rows[0].contact_email,'customer@example.com');
  assert.equal(calls[0].url.pathname,'/rest/v1/rpc/admin_list_customers');
  assert.equal(calls[0].options.headers.Authorization,'Bearer '+token);
});


test('login failures return a safe actionable credentials message',async t=>{
  const server=api(async()=>Response.json({error:'invalid_credentials'},{status:400}));
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const response=await fetch('http://127.0.0.1:'+server.address().port+'/v1/login',{
    method:'POST',
    headers:{'content-type':'application/json'},
    body:JSON.stringify({email:'admin@example.org',password:'wrong-password'}),
  });
  assert.equal(response.status,401);
  assert.deepEqual(await response.json(),{
    error:'Invalid email or password. Use Forgot password to reset it.',
    code:'AUTH_INVALID_CREDENTIALS',
  });
});

test('duplicate signup stays non-enumerating and asks the user to check or recover access',async t=>{
  const server=api(async()=>Response.json({user:{id:'existing-user-fixture'}}));
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const response=await fetch('http://127.0.0.1:'+server.address().port+'/v1/register',{
    method:'POST',
    headers:{'content-type':'application/json'},
    body:JSON.stringify({email:'existing@example.org',password:'valid-password-123',fullName:'Existing User'}),
  });
  assert.equal(response.status,202);
  assert.deepEqual(await response.json(),{requires_email_confirmation:true});
});


test('admin customer creation verifies the live administrator role before inviting and updating the profile',async t=>{
  const calls=[];
  const userId='22222222-2222-4222-8222-222222222222';
  const server=api(async(url,options)=>{
    calls.push({url,options});
    if(url.pathname==='/rest/v1/rpc/current_user_role') return Response.json('admin');
    if(url.pathname==='/auth/v1/invite') return Response.json({id:userId,email:'new@example.org'});
    if(url.pathname==='/rest/v1/profiles') return Response.json([{
      id:userId,display_name:'New Customer',contact_email:'new@example.org',
      phone:'+85512345678',home_country:'Cambodia',created_at:'2026-12-20T00:00:00.000Z'
    }]);
    throw new Error('Unexpected upstream request');
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const token='Bearer header.'+Buffer.from(JSON.stringify({sub:'11111111-1111-4111-8111-111111111111'})).toString('base64url')+'.signature';
  const response=await fetch('http://127.0.0.1:'+server.address().port+'/v1/admin/customers',{
    method:'POST',
    headers:{authorization:token,'content-type':'application/json'},
    body:JSON.stringify({email:' NEW@example.org ',fullName:' New Customer ',phone:'+85512345678',homeCountry:'Cambodia'}),
  });
  assert.equal(response.status,201);
  const result=await response.json();
  assert.equal(result.id,userId);
  assert.deepEqual(calls.map(call=>call.url.pathname),[
    '/rest/v1/rpc/current_user_role','/auth/v1/invite','/rest/v1/profiles'
  ]);
  assert.equal(calls[0].options.headers.Authorization,token);
  assert.equal(calls[1].options.headers.Authorization,'Bearer service-role-fixture');
  assert.deepEqual(JSON.parse(calls[1].options.body),{
    email:'new@example.org',data:{full_name:'New Customer'}
  });
  assert.equal(calls[2].url.searchParams.get('id'),'eq.'+userId);
  assert.deepEqual(JSON.parse(calls[2].options.body),{
    phone:'+85512345678',home_country:'Cambodia'
  });
});

test('admin customer creation rejects non-admin roles and invalid input without privileged calls',async t=>{
  let calls=0;
  const server=api(async()=>{calls++;return Response.json('operator');});
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const token='Bearer header.'+Buffer.from(JSON.stringify({sub:'11111111-1111-4111-8111-111111111111'})).toString('base64url')+'.signature';
  const send=body=>fetch('http://127.0.0.1:'+server.address().port+'/v1/admin/customers',{
    method:'POST',headers:{authorization:token,'content-type':'application/json'},body:JSON.stringify(body),
  });
  assert.equal((await send({email:'new@example.org',fullName:'New Customer'})).status,403);
  assert.equal(calls,1);
  assert.equal((await send({email:'not-an-email',fullName:'New Customer'})).status,400);
  assert.equal((await send({email:'new@example.org',fullName:'X',role:'admin'})).status,400);
  assert.equal(calls,1);
});

test('admin customer creation rolls back the invited Auth user if profile completion fails',async t=>{
  const calls=[];
  const userId='33333333-3333-4333-8333-333333333333';
  const server=api(async(url,options)=>{
    calls.push({url,options});
    if(url.pathname==='/rest/v1/rpc/current_user_role') return Response.json('owner');
    if(url.pathname==='/auth/v1/invite') return Response.json({id:userId});
    if(url.pathname==='/rest/v1/profiles') return Response.json([]);
    if(url.pathname==='/auth/v1/admin/users/'+userId) return Response.json({});
    throw new Error('Unexpected upstream request');
  });
  await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
  t.after(()=>server.close());
  const token='Bearer header.'+Buffer.from(JSON.stringify({sub:'11111111-1111-4111-8111-111111111111'})).toString('base64url')+'.signature';
  const response=await fetch('http://127.0.0.1:'+server.address().port+'/v1/admin/customers',{
    method:'POST',headers:{authorization:token,'content-type':'application/json'},
    body:JSON.stringify({email:'new@example.org',fullName:'New Customer'}),
  });
  assert.equal(response.status,503);
  assert.equal(calls.at(-1).options.method,'DELETE');
  assert.equal(calls.at(-1).url.pathname,'/auth/v1/admin/users/'+userId);
});


test('customer support tickets and notifications use authenticated owner-scoped routes', async t => {
  const calls = [];
  const server = api(async (url, options) => {
    calls.push({url, options});
    if (url.pathname.endsWith('/support_tickets')) return Response.json([{id:'ticket-1'}], {status:options.method === 'POST' ? 201 : 200});
    if (url.pathname.endsWith('/notifications')) return Response.json([{id:'notification-1'}]);
    return Response.json([]);
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());
  const base = 'http://127.0.0.1:' + server.address().port;
  const userId = '11111111-1111-4111-8111-111111111111';
  const token = 'Bearer header.' + Buffer.from(JSON.stringify({sub:userId})).toString('base64url') + '.signature';

  assert.equal((await fetch(base + '/v1/support/tickets')).status, 401);
  assert.equal((await fetch(base + '/v1/notifications')).status, 401);

  const created = await fetch(base + '/v1/support/tickets', {
    method:'POST',
    headers:{authorization:token,'content-type':'application/json'},
    body:JSON.stringify({subject:'Booking question',message:'Please help with my booking.'}),
  });
  assert.equal(created.status, 201);
  assert.equal(calls[0].url.pathname, '/rest/v1/support_tickets');
  assert.deepEqual(JSON.parse(calls[0].options.body), {
    subject:'Booking question',message:'Please help with my booking.',user_id:userId,
  });
  assert.equal(calls[0].options.headers.Prefer, 'return=representation');

  const notifications = await fetch(base + '/v1/notifications', {headers:{authorization:token}});
  assert.equal(notifications.status, 200);
  assert.equal(calls[1].url.pathname, '/rest/v1/notifications');

  const marked = await fetch(base + '/v1/notifications/22222222-2222-4222-8222-222222222222', {
    method:'PATCH',
    headers:{authorization:token,'content-type':'application/json'},
    body:JSON.stringify({read:true}),
  });
  assert.equal(marked.status, 200);
  assert.match(JSON.parse(calls[2].options.body).read_at, /^\d{4}-\d\d-/);
});

test('support ticket admin updates reject invalid payloads and require authentication', async t => {
  let calls = 0;
  const server = api(async (url, options) => {
    calls++;
    assert.equal(url.pathname, '/rest/v1/support_tickets');
    assert.equal(url.searchParams.get('id'), 'eq.22222222-2222-4222-8222-222222222222');
    assert.equal(JSON.parse(options.body).status, 'resolved');
    return Response.json([{status:'resolved'}]);
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());
  const base = 'http://127.0.0.1:' + server.address().port;
  assert.equal((await fetch(base + '/v1/admin/support/tickets')).status, 401);
  const token = 'Bearer header.' + Buffer.from(JSON.stringify({sub:'11111111-1111-4111-8111-111111111111'})).toString('base64url') + '.signature';
  const invalid = await fetch(base + '/v1/admin/support/tickets/22222222-2222-4222-8222-222222222222', {
    method:'PATCH',headers:{authorization:token,'content-type':'application/json'},body:JSON.stringify({status:'admin'}),
  });
  assert.equal(invalid.status, 400);
  assert.equal(calls, 0);
  const updated = await fetch(base + '/v1/admin/support/tickets/22222222-2222-4222-8222-222222222222', {
    method:'PATCH',headers:{authorization:token,'content-type':'application/json'},
    body:JSON.stringify({status:'resolved',admin_reply:'Resolved after review.'}),
  });
  assert.equal(updated.status, 200);
  assert.equal(calls, 1);
});

test('registration returns 202 when Supabase requires email confirmation', async (t) => {
  const calls = [];
  const server = api(async (url, options) => {
    calls.push({ url, options });
    return Response.json({
      user: { id: '11111111-1111-4111-8111-111111111111' },
    });
  });

  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());

  const response = await fetch(
    'http://127.0.0.1:' + server.address().port + '/v1/register',
    {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({
        fullName: 'New Traveller',
        email: 'new@example.org',
        password: 'valid-password-123',
      }),
    },
  );

  assert.equal(response.status, 202);
  assert.deepEqual(await response.json(), { requires_email_confirmation: true });
  assert.equal(calls.length, 1);
  assert.equal(calls[0].url.pathname, '/auth/v1/signup');
  assert.equal(
    calls[0].url.searchParams.get('redirect_to'),
    'https://app.example.org/auth/sign-in',
  );
  assert.deepEqual(JSON.parse(calls[0].options.body), {
    email: 'new@example.org',
    password: 'valid-password-123',
    data: { full_name: 'New Traveller' },
  });
});
