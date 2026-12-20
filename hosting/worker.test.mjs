import test from 'node:test';
import assert from 'node:assert/strict';
import {handleRequest} from './worker.mjs';

const env = {
  SUPABASE_URL: 'https://projectref.supabase.co',
  SUPABASE_PUBLISHABLE_KEY: 'sb_publishable_test_key',
  WEB_ORIGIN: 'https://booking.example.org',
};
const request = (path, init = {}) =>
  new Request('https://api.example.workers.dev' + path, init);
const token = 'header.payload.signature';
const userId = '11111111-1111-4111-8111-111111111111';
const userToken = () => {
  const payload = btoa(JSON.stringify({sub: userId}))
    .replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
  return 'header.' + payload + '.signature';
};

test('root and liveness are available without database configuration', async () => {
  const root = await handleRequest(request('/'), {});
  assert.equal(root.status, 200);
  assert.deepEqual(await root.json(), {
    service: 'Cambodia Trip Booking API',
    status: 'online',
    health: '/health/live',
  });
  const live = await handleRequest(request('/health/live'), {});
  assert.equal(live.status, 200);
  assert.deepEqual(await live.json(), {status: 'alive'});
  assert.equal(live.headers.get('cache-control'), 'no-store');
  assert.equal((await handleRequest(request('/unknown'), {})).status, 404);
});

test('CORS accepts only the configured origin and answers preflight', async () => {
  const denied = await handleRequest(request('/v1/trips', {
    headers: {origin: 'https://attacker.example'},
  }), env);
  assert.equal(denied.status, 403);

  const preflight = await handleRequest(request('/v1/trips', {
    method: 'OPTIONS',
    headers: {origin: env.WEB_ORIGIN},
  }), env);
  assert.equal(preflight.status, 204);
  assert.equal(preflight.headers.get('access-control-allow-origin'), env.WEB_ORIGIN);
  assert.equal(preflight.headers.get('access-control-allow-methods'),
    'GET, POST, PATCH, DELETE, HEAD, OPTIONS');
});

test('public catalogue reads forward the publishable key and preserve query parameters', async () => {
  let call;
  const result = await handleRequest(request('/v1/trips?lang=km', {
    headers: {origin: env.WEB_ORIGIN},
  }), env, async (url, options) => {
    call = {url, options};
    return Response.json([{id: 'angkor_wat'}]);
  });
  assert.equal(result.status, 200);
  assert.deepEqual(await result.json(), [{id: 'angkor_wat'}]);
  assert.equal(call.url.pathname, '/rest/v1/trips');
  assert.equal(call.url.searchParams.get('status'), 'eq.published');
  assert.equal(call.url.searchParams.get('lang'), 'km');
  assert.equal(call.options.headers.apikey, env.SUPABASE_PUBLISHABLE_KEY);
  assert.equal(call.options.redirect, 'error');
});

test('booking and account endpoints reject missing bearer tokens', async () => {
  let calls = 0;
  const result = await handleRequest(request('/v1/bookings'), env, async () => {
    calls++;
    return Response.json([]);
  });
  assert.equal(result.status, 401);
  assert.equal(calls, 0);
});

test('profile reads are scoped to the JWT subject and forwarded for upstream validation', async () => {
  let call;
  const result = await handleRequest(request('/v1/profile', {
    headers: {authorization: 'Bearer ' + userToken()},
  }), env, async (url, options) => {
    call = {url, options};
    return Response.json([{id: userId}]);
  });
  assert.equal(result.status, 200);
  assert.equal(call.url.searchParams.get('id'), 'eq.' + userId);
  assert.equal(call.url.searchParams.get('select'),
    'display_name,phone,contact_email,home_country');
  assert.equal(call.options.headers.Authorization, 'Bearer ' + userToken());
});

test('admin catalogue rejects unsafe payloads before contacting Supabase', async () => {
  let calls = 0;
  const result = await handleRequest(request('/v1/admin/destinations', {
    method: 'POST',
    headers: {
      authorization: 'Bearer ' + token,
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      id: 'invalid_slug!',
      name: 'Invalid',
      province: 'Test',
      category: 'beaches',
    }),
  }), env, async () => {
    calls++;
    return Response.json([]);
  });
  assert.equal(result.status, 400);
  assert.equal(calls, 0);
});

test('valid admin catalogue creation uses fixed resource path and returns 201', async () => {
  let call;
  const payload = {
    id: 'koh_rong',
    name: 'Koh Rong',
    province: 'Preah Sihanouk',
    category: 'beaches',
    is_published: false,
  };
  const result = await handleRequest(request('/v1/admin/destinations', {
    method: 'POST',
    headers: {
      authorization: 'Bearer ' + token,
      'content-type': 'application/json',
    },
    body: JSON.stringify(payload),
  }), env, async (url, options) => {
    call = {url, options};
    return Response.json([payload], {status: 201});
  });
  assert.equal(result.status, 201);
  assert.deepEqual(await result.json(), [payload]);
  assert.equal(call.url.pathname, '/rest/v1/destinations');
  assert.equal(call.options.headers.Prefer, 'return=representation');
});

test('login and password recovery use Supabase Auth and safe response shapes', async () => {
  let calls = [];
  const login = await handleRequest(request('/v1/login', {
    method: 'POST',
    headers: {'content-type': 'application/json'},
    body: JSON.stringify({email: 'person@example.org', password: 'secret'}),
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json({access_token: 'access.token.value', refresh_token: 'refresh'});
  });
  assert.equal(login.status, 200);
  assert.deepEqual(await login.json(), {
    access_token: 'access.token.value',
    refresh_token: 'refresh',
  });
  assert.equal(calls[0].url.pathname, '/auth/v1/token');

  const recovery = await handleRequest(request('/v1/password/recovery', {
    method: 'POST',
    headers: {'content-type': 'application/json'},
    body: JSON.stringify({email: 'person@example.org'}),
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json({});
  });
  assert.equal(recovery.status, 200);
  assert.equal(calls[1].url.pathname, '/auth/v1/recover');
  assert.equal(calls[1].url.searchParams.get('redirect_to'),
    env.WEB_ORIGIN + '/auth/reset-password');
});

test('invalid Supabase configuration fails closed and upstream errors are sanitized', async () => {
  const missingConfig = await handleRequest(request('/v1/trips'), {});
  assert.equal(missingConfig.status, 503);

  const upstreamFailure = await handleRequest(request('/v1/trips'), env, async () =>
    new Response('internal database details', {status: 500}));
  assert.equal(upstreamFailure.status, 503);
  assert.deepEqual(await upstreamFailure.json(), {error: 'Request unsuccessful'});
});
