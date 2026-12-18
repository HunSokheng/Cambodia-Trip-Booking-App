import test from 'node:test';
import assert from 'node:assert/strict';
process.env.SUPABASE_URL='https://test.supabase.co';
process.env.SUPABASE_PUBLISHABLE_KEY='sb_publishable_test';
process.env.WEB_ORIGIN='https://app.example.org';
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
