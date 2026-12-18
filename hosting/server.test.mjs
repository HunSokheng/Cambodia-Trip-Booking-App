import test from 'node:test';
import assert from 'node:assert/strict';
process.env.SUPABASE_URL='https://test.supabase.co';
process.env.SUPABASE_PUBLISHABLE_KEY='sb_publishable_test';
process.env.WEB_ORIGIN='https://app.example.org';
const {api}=await import('./server.mjs');
test('API routes reject unauthenticated and invalid requests',async t=>{
 const calls=[]; const server=api(async(url,options)=>{calls.push({url,options});if(url.pathname.includes('token'))return Response.json({access_token:'a.b.c',refresh_token:'hidden'});return Response.json([]);});
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));t.after(()=>server.close());
 const get=(path,options)=>fetch('http://127.0.0..1:'+server.address().port+path,options);
 assert.equal((await get('/v1/bookings')).status,401);
 assert.equal((await get('/v1/trips?select=*')).status,404);
 assert.equal((await get('/v1/trips',{headers:{origin:'https://wrong.example'}})).status,403);
 assert.equal(calls.length,0);
 assert.equal((await get('/health/ready')).status,200);
 const login=await get('/v1/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({email:'test@example.org',password:'fixture'})});
 assert.deepEqual(await login.json(),{access_token:'a.b.c'});
});
