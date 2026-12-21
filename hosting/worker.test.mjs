import test from 'node:test';
import assert from 'node:assert/strict';
import {handleRequest} from './worker.mjs';

const allowRateLimit = {limit: async () => ({success: true})};
const env = {
  SUPABASE_URL: 'https://projectref.supabase.co',
  SUPABASE_PUBLISHABLE_KEY: 'sb_publishable_test_key',
  WEB_ORIGIN: 'https://booking.example.org',
  AUTH_RATE_LIMITER: allowRateLimit,
  API_RATE_LIMITER: allowRateLimit,
};
const request = (path, init = {}) => {
  const headers = new Headers(init.headers);
  if (!headers.has('cf-connecting-ip')) headers.set('cf-connecting-ip', '198.51.100.7');
  return new Request('https://api.example.workers.dev' + path, {...init, headers});
};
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

test('rate limits authentication and API requests and fails closed when a binding is absent', async () => {
  let authKey = '';
  const blockedAuth = await handleRequest(request('/v1/login', {
    method: 'POST',
    headers: {'content-type': 'application/json'},
    body: JSON.stringify({email: 'test@example.org', password: 'password'}),
  }), {
    ...env,
    AUTH_RATE_LIMITER: {limit: async ({key}) => { authKey = key; return {success: false}; }},
  });
  assert.equal(blockedAuth.status, 429);
  assert.equal(authKey, 'auth:198.51.100.7');

  let apiKey = '';
  const blockedApi = await handleRequest(request('/v1/trips'), {
    ...env,
    API_RATE_LIMITER: {limit: async ({key}) => { apiKey = key; return {success: false}; }},
  });
  assert.equal(blockedApi.status, 429);
  assert.equal(apiKey, 'api:198.51.100.7');

  const missingBinding = await handleRequest(request('/v1/trips'), {
    SUPABASE_URL: env.SUPABASE_URL,
    SUPABASE_PUBLISHABLE_KEY: env.SUPABASE_PUBLISHABLE_KEY,
    WEB_ORIGIN: env.WEB_ORIGIN,
  });
  assert.equal(missingBinding.status, 503);
});

test('public catalogue reads use fixed upstream filters and the publishable key', async () => {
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
  assert.equal(call.url.searchParams.has('lang'), false);
  assert.equal(call.options.headers.apikey, env.SUPABASE_PUBLISHABLE_KEY);
  assert.equal(call.options.redirect, 'manual');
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

test('customer favorites list, create, and delete use authenticated RLS-scoped requests', async () => {
  const favoriteId = '22222222-2222-4222-8222-222222222222';
  const calls = [];
  const get = await handleRequest(request('/v1/favorites', {
    headers: {origin: env.WEB_ORIGIN, authorization: 'Bearer ' + userToken()},
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json([{id: favoriteId, trip_id: 'angkor'}]);
  });
  assert.equal(get.status, 200);
  assert.equal(calls[0].url.pathname, '/rest/v1/favorites');
  assert.equal(calls[0].options.headers.Authorization, 'Bearer ' + userToken());
  assert.equal(calls[0].url.searchParams.get('order'), 'created_at.desc');

  const create = await handleRequest(request('/v1/favorites', {
    method: 'POST',
    headers: {
      origin: env.WEB_ORIGIN,
      authorization: 'Bearer ' + userToken(),
      'content-type': 'application/json',
    },
    body: JSON.stringify({trip_id: 'angkor'}),
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json([{id: favoriteId, trip_id: 'angkor'}]);
  });
  assert.equal(create.status, 201);
  assert.deepEqual(JSON.parse(calls[1].options.body), {
    trip_id: 'angkor',
    user_id: userId,
  });
  assert.equal(calls[1].options.headers.Prefer, 'return=representation');

  const remove = await handleRequest(request('/v1/favorites/' + favoriteId, {
    method: 'DELETE',
    headers: {origin: env.WEB_ORIGIN, authorization: 'Bearer ' + userToken()},
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json([{id: favoriteId}]);
  });
  assert.equal(remove.status, 200);
  assert.equal(calls[2].url.pathname, '/rest/v1/favorites');
  assert.equal(calls[2].url.searchParams.get('id'), 'eq.' + favoriteId);
  assert.equal(calls[2].options.headers.Prefer, 'return=representation');
});

test('customer favorites reject invalid payloads and malformed favorite IDs before upstream access', async () => {
  let calls = 0;
  const invalid = await handleRequest(request('/v1/favorites', {
    method: 'POST',
    headers: {
      origin: env.WEB_ORIGIN,
      authorization: 'Bearer ' + userToken(),
      'content-type': 'application/json',
    },
    body: JSON.stringify({trip_id: 'angkor', destination_id: 'koh-rong'}),
  }), env, async () => {
    calls++;
    return Response.json([]);
  });
  assert.equal(invalid.status, 400);
  const malformed = await handleRequest(request('/v1/favorites/not-a-uuid', {
    method: 'DELETE',
    headers: {origin: env.WEB_ORIGIN, authorization: 'Bearer ' + userToken()},
  }), env, async () => {
    calls++;
    return Response.json([]);
  });
  assert.equal(malformed.status, 404);
  assert.equal(calls, 0);
});

test('customer support tickets and notifications use authenticated owner-scoped routes', async () => {
  const calls = [];
  const created = await handleRequest(request('/v1/support/tickets', {
    method: 'POST',
    headers: {authorization: 'Bearer ' + userToken(), 'content-type': 'application/json'},
    body: JSON.stringify({subject: 'Booking question', message: 'Please help with my booking.'}),
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json([{id: 'ticket-1', user_id: userId}], {status: 201});
  });
  assert.equal(created.status, 201);
  assert.equal(calls[0].url.pathname, '/rest/v1/support_tickets');
  assert.deepEqual(JSON.parse(calls[0].options.body), {
    subject: 'Booking question',
    message: 'Please help with my booking.',
    user_id: userId,
  });

  const notifications = await handleRequest(request('/v1/notifications', {
    headers: {authorization: 'Bearer ' + userToken()},
  }), env, async (url) => {
    calls.push({url});
    return Response.json([{id: 'notification-1', notification_type: 'booking'}]);
  });
  assert.equal(notifications.status, 200);
  assert.equal(calls[1].url.pathname, '/rest/v1/notifications');

  const mark = await handleRequest(request('/v1/notifications/22222222-2222-4222-8222-222222222222', {
    method: 'PATCH',
    headers: {authorization: 'Bearer ' + userToken(), 'content-type': 'application/json'},
    body: JSON.stringify({read: true}),
  }), env, async (url, options) => {
    calls.push({url, options});
    return Response.json([{id: 'notification-1'}]);
  });
  assert.equal(mark.status, 200);
  assert.equal(calls[2].url.pathname, '/rest/v1/notifications');
  assert.match(JSON.parse(calls[2].options.body).read_at, /^\d{4}-\d\d-/);
});

test('support staff ticket updates are validated and admin reads require authentication', async () => {
  const anonymousTicketList = await handleRequest(request('/v1/support/tickets'), env);
  assert.equal(anonymousTicketList.status, 401);
  const anonymousNotifications = await handleRequest(request('/v1/notifications'), env);
  assert.equal(anonymousNotifications.status, 401);
  const anonymousAdminList = await handleRequest(request('/v1/admin/support/tickets'), env);
  assert.equal(anonymousAdminList.status, 401);

  let calls = 0;
  const invalidCreate = await handleRequest(request('/v1/support/tickets', {
    method: 'POST',
    headers: {authorization: 'Bearer ' + userToken(), 'content-type': 'application/json'},
    body: JSON.stringify({subject: 'Short', message: 'Too short', user_id: 'attacker'}),
  }), env, async () => { calls++; return Response.json([]); });
  assert.equal(invalidCreate.status, 400);

  const updated = await handleRequest(request('/v1/admin/support/tickets/22222222-2222-4222-8222-222222222222', {
    method: 'PATCH',
    headers: {authorization: 'Bearer ' + userToken(), 'content-type': 'application/json'},
    body: JSON.stringify({status: 'resolved', admin_reply: 'Resolved after review.'}),
  }), env, async (url, options) => {
    calls++;
    assert.equal(url.pathname, '/rest/v1/support_tickets');
    assert.equal(url.searchParams.get('id'), 'eq.22222222-2222-4222-8222-222222222222');
    assert.deepEqual(JSON.parse(options.body).status, 'resolved');
    return Response.json([{status: 'resolved'}]);
  });
  assert.equal(updated.status, 200);
  assert.equal(calls, 1);

  const invalidStatus = await handleRequest(request('/v1/admin/support/tickets/22222222-2222-4222-8222-222222222222', {
    method: 'PATCH',
    headers: {authorization: 'Bearer ' + userToken(), 'content-type': 'application/json'},
    body: JSON.stringify({status: 'admin'}),
  }), env, async () => { calls++; return Response.json([]); });
  assert.equal(invalidStatus.status, 400);
  assert.equal(calls, 1);
});

test('admin customer directory and invitations proxy only to the fixed Render API origin', async () => {
  const proxyEnv = {
    ...env,
    ADMIN_API_ORIGIN: 'https://cambodia-trip-booking-production-api.onrender.com',
  };
  const calls = [];
  const list = await handleRequest(request('/v1/admin/customers', {
    headers: {origin: env.WEB_ORIGIN, authorization: 'Bearer ' + userToken()},
  }), proxyEnv, async () => {
    throw new Error('Admin customer requests must not go directly to Supabase');
  }, async (url, options) => {
    calls.push({url, options});
    return Response.json([{id: userId, display_name: 'Customer'}]);
  });
  assert.equal(list.status, 200);
  assert.equal(calls[0].url.origin, proxyEnv.ADMIN_API_ORIGIN);
  assert.equal(calls[0].url.pathname, '/v1/admin/customers');
  assert.equal(calls[0].options.headers.get('authorization'), 'Bearer ' + userToken());
  assert.equal(calls[0].options.headers.get('origin'), env.WEB_ORIGIN);

  const create = await handleRequest(request('/v1/admin/customers', {
    method: 'POST',
    headers: {
      origin: env.WEB_ORIGIN,
      authorization: 'Bearer ' + userToken(),
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      email: 'new@example.org',
      fullName: 'New Customer',
      phone: '',
      homeCountry: 'Cambodia',
    }),
  }), proxyEnv, async () => {
    throw new Error('Admin customer requests must not go directly to Supabase');
  }, async (url, options) => {
    calls.push({url, options});
    return Response.json({id: userId, contact_email: 'new@example.org'}, {status: 201});
  });
  assert.equal(create.status, 201);
  assert.equal(calls[1].options.method, 'POST');
  assert.equal(JSON.parse(calls[1].options.body).email, 'new@example.org');
});

test('admin customer proxy fails closed without its configured origin and rejects alternate hosts', async () => {
  let calls = 0;
  const headers = {origin: env.WEB_ORIGIN, authorization: 'Bearer ' + userToken()};
  const missing = await handleRequest(request('/v1/admin/customers', {headers}), env,
    async () => { calls++; return Response.json([]); },
    async () => { calls++; return Response.json([]); });
  assert.equal(missing.status, 503);

  const stagingCalls = [];
  const staging = await handleRequest(request('/v1/admin/customers', {headers}), {
    ...env,
    ADMIN_API_ORIGIN: 'https://cambodia-trip-booking-staging-api.onrender.com',
  }, async () => { throw new Error('Expected fixed Render proxy'); },
  async (url, options) => {
    stagingCalls.push({url, options});
    return Response.json([{id: userId}]);
  });
  assert.equal(staging.status, 200);
  assert.equal(stagingCalls[0].url.origin, 'https://cambodia-trip-booking-staging-api.onrender.com');

  const alternate = await handleRequest(request('/v1/admin/customers', {headers}), {
    ...env,
    ADMIN_API_ORIGIN: 'https://attacker.example',
  }, async () => { calls++; return Response.json([]); },
  async () => { calls++; return Response.json([]); });
  assert.equal(alternate.status, 503);
  assert.equal(calls, 0);
});

