const routes = new Map([
  ['GET /v1/destinations', 'destinations?is_published=eq.true&order=name.asc'],
  ['GET /v1/trips', 'trips?select=*,destinations!inner(id)&status=eq.published&destinations.is_published=eq.true&order=id.asc'],
  ['GET /health/ready', 'trips?select=id,destinations!inner(id)&limit=1'],
  ['GET /v1/profile', 'profiles?select=display_name,phone,contact_email,home_country'],
  ['GET /v1/me/role', 'rpc/current_user_role'],
  ['POST /v1/profile', 'rpc/save_traveller'],
  ['GET /v1/bookings', 'booking_requests?order=created_at.desc'],
  ['GET /v1/favorites', 'favorites?select=id,created_at,destination_id,trip_id,destinations(id,name,province,image_asset),trips(id,title,destination_id,image_asset)&order=created_at.desc'],
  ['GET /v1/notifications', 'notifications?select=id,notification_type,title,message,read_at,created_at&order=created_at.desc'],
  ['GET /v1/support/tickets', 'support_tickets?select=id,subject,message,status,admin_reply,created_at,updated_at&order=created_at.desc'],
  ['POST /v1/support/tickets', 'support_tickets'],
  ['GET /v1/admin/support/tickets', 'support_tickets?select=id,user_id,subject,message,status,admin_reply,created_at,updated_at,profiles(display_name,contact_email)&order=created_at.desc'],
  ['GET /v1/admin/bookings', 'booking_requests?order=created_at.desc'],
  ['POST /v1/bookings', 'rpc/request_trip'],
  ['POST /v1/bookings/payment', 'rpc/submit_aba_payment'],
  ['POST /v1/admin/bookings/payment', 'rpc/admin_review_payment'],
  ['POST /v1/bookings/cancel', 'rpc/cancel_trip_request'],
  ['POST /v1/login', 'token?grant_type=password'],
  ['POST /v1/register', 'signup'],
  ['POST /v1/refresh', 'token?grant_type=refresh_token'],
  ['POST /v1/logout', 'logout?scope=local'],
  ['POST /v1/password/recovery', 'recover'],
  ['POST /v1/password/update', 'user'],
]);

const catalogSlug = value =>
  typeof value === 'string' && /^[a-z0-9][a-z0-9_-]{0,79}$/.test(value);
const plainObject = value =>
  value !== null && typeof value === 'object' && !Array.isArray(value);
const validText = (value, max, min = 0) =>
  typeof value === 'string' && value.length >= min && value.length <= max;
const validBoolean = value => typeof value === 'boolean';
const validStringArray = (value, maxItems, maxLength) =>
  Array.isArray(value) && value.length <= maxItems &&
  value.every(item => validText(item, maxLength));
const validWeekdays = value =>
  Array.isArray(value) && value.length <= 7 &&
  value.every(day => Number.isInteger(day) && day >= 1 && day <= 7) &&
  new Set(value).size === value.length;
const validItinerary = value =>
  Array.isArray(value) && value.length <= 50 &&
  value.every(step => plainObject(step) &&
    Object.keys(step).every(key => ['time', 'title', 'detail'].includes(key)) &&
    validText(step.title, 240, 1) &&
    (step.time === undefined || validText(step.time, 40)) &&
    (step.detail === undefined || validText(step.detail, 1000)));

function validCatalogPayload(resource, method, data) {
  if (!plainObject(data)) return false;
  const destinationFields = new Set([
    'id', 'name', 'khmer_name', 'province', 'category', 'tagline',
    'description', 'image_asset', 'best_time_to_visit', 'suggested_stay',
    'getting_there', 'entry_info', 'highlights', 'travel_tips',
    'is_featured', 'is_published',
  ]);
  const tripFields = new Set([
    'id', 'destination_id', 'title', 'summary', 'image_asset',
    'price_per_person', 'currency', 'duration_label', 'duration_days',
    'departure_point', 'departure_time', 'departure_weekdays',
    'max_group_size', 'host_name', 'host_bio', 'languages', 'included',
    'not_included', 'itinerary', 'is_popular', 'status',
  ]);
  const fields = resource === 'destinations' ? destinationFields : tripFields;
  if (Object.keys(data).length === 0 ||
      Object.keys(data).some(key => !fields.has(key)) ||
      (method === 'PATCH' && Object.hasOwn(data, 'id'))) return false;
  if (method === 'POST' &&
      !['id', ...(resource === 'destinations'
        ? ['name', 'province', 'category']
        : ['destination_id', 'title', 'price_per_person', 'duration_days', 'max_group_size'])]
        .every(key => Object.hasOwn(data, key))) return false;
  if (Object.hasOwn(data, 'id') && !catalogSlug(data.id)) return false;

  if (resource === 'destinations') {
    if (Object.hasOwn(data, 'name') && !validText(data.name, 160, 1)) return false;
    if (Object.hasOwn(data, 'khmer_name') && !validText(data.khmer_name, 160)) return false;
    if (Object.hasOwn(data, 'province') && !validText(data.province, 100, 1)) return false;
    if (Object.hasOwn(data, 'category') &&
        !['temples', 'beaches', 'nature', 'city', 'culture'].includes(data.category)) return false;
    if (Object.hasOwn(data, 'tagline') && !validText(data.tagline, 240)) return false;
    if (Object.hasOwn(data, 'description') && !validText(data.description, 10000)) return false;
    if (Object.hasOwn(data, 'image_asset') && !validText(data.image_asset, 512)) return false;
    if (Object.hasOwn(data, 'best_time_to_visit') && !validText(data.best_time_to_visit, 200)) return false;
    if (Object.hasOwn(data, 'suggested_stay') && !validText(data.suggested_stay, 120)) return false;
    if (Object.hasOwn(data, 'getting_there') && !validText(data.getting_there, 2000)) return false;
    if (Object.hasOwn(data, 'entry_info') && !validText(data.entry_info, 500)) return false;
    if (Object.hasOwn(data, 'highlights') && !validStringArray(data.highlights, 30, 500)) return false;
    if (Object.hasOwn(data, 'travel_tips') && !validStringArray(data.travel_tips, 30, 500)) return false;
    if (Object.hasOwn(data, 'is_featured') && !validBoolean(data.is_featured)) return false;
    if (Object.hasOwn(data, 'is_published') && !validBoolean(data.is_published)) return false;
    return true;
  }

  if (Object.hasOwn(data, 'destination_id') && !catalogSlug(data.destination_id)) return false;
  if (Object.hasOwn(data, 'title') && !validText(data.title, 180, 1)) return false;
  if (Object.hasOwn(data, 'summary') && !validText(data.summary, 5000)) return false;
  if (Object.hasOwn(data, 'image_asset') && !validText(data.image_asset, 512)) return false;
  if (Object.hasOwn(data, 'price_per_person') &&
      (typeof data.price_per_person !== 'number' || !Number.isInteger(data.price_per_person) ||
       data.price_per_person < 0 || data.price_per_person > 99999999.99)) return false;
  if (Object.hasOwn(data, 'currency') && data.currency !== 'USD') return false;
  if (Object.hasOwn(data, 'duration_label') && !validText(data.duration_label, 100)) return false;
  if (Object.hasOwn(data, 'duration_days') &&
      (!Number.isInteger(data.duration_days) || data.duration_days < 1 || data.duration_days > 365)) return false;
  if (Object.hasOwn(data, 'departure_point') && !validText(data.departure_point, 240)) return false;
  if (Object.hasOwn(data, 'departure_time') && !validText(data.departure_time, 30)) return false;
  if (Object.hasOwn(data, 'departure_weekdays') && !validWeekdays(data.departure_weekdays)) return false;
  if (Object.hasOwn(data, 'max_group_size') &&
      (!Number.isInteger(data.max_group_size) || data.max_group_size < 1 || data.max_group_size > 100)) return false;
  if (Object.hasOwn(data, 'host_name') && !validText(data.host_name, 120)) return false;
  if (Object.hasOwn(data, 'host_bio') && !validText(data.host_bio, 2000)) return false;
  if (Object.hasOwn(data, 'languages') && !validStringArray(data.languages, 30, 120)) return false;
  if (Object.hasOwn(data, 'included') && !validStringArray(data.included, 30, 240)) return false;
  if (Object.hasOwn(data, 'not_included') && !validStringArray(data.not_included, 30, 240)) return false;
  if (Object.hasOwn(data, 'itinerary') && !validItinerary(data.itinerary)) return false;
  if (Object.hasOwn(data, 'is_popular') && !validBoolean(data.is_popular)) return false;
  if (Object.hasOwn(data, 'status') && !['draft', 'published', 'archived'].includes(data.status)) return false;
  return true;
}

function matchCatalogRoute(method, pathname) {
  const match = /^\/v1\/admin\/(destinations|trips)(?:\/([a-z0-9][a-z0-9_-]{0,79}))?$/.exec(pathname);
  if (!match) return null;
  const [, resource, id] = match;
  if (!id && method === 'GET') {
    return {
      resource,
      path: resource === 'trips'
        ? 'trips?select=*,destinations(id,name,province)&order=id.asc'
        : 'destinations?order=name.asc',
    };
  }
  if (!id && method === 'POST') return {resource, path: resource};
  if (id && method === 'PATCH') return {resource, id, path: resource + '?id=eq.' + encodeURIComponent(id)};
  if (id && method === 'DELETE') return {resource, id, path: resource + '?id=eq.' + encodeURIComponent(id)};
  return null;
}

function validFavoritePayload(data) {
  const keys = Object.keys(data);
  return keys.length === 1 &&
    ((keys[0] === 'trip_id' && catalogSlug(data.trip_id)) ||
     (keys[0] === 'destination_id' && catalogSlug(data.destination_id)));
}

function matchFavoriteRoute(method, pathname) {
  if (pathname === '/v1/favorites' && method === 'GET') {
    return {kind: 'list', path: routes.get('GET /v1/favorites')};
  }
  if (pathname === '/v1/favorites' && method === 'POST') {
    return {kind: 'create', path: 'favorites'};
  }
  const match = new RegExp('^/v1/favorites/([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$', 'i').exec(pathname);
  if (match && method === 'DELETE') {
    return {kind: 'delete', path: 'favorites?id=eq.' + encodeURIComponent(match[1])};
  }
  return null;
}

function matchSupportTicketRoute(method, pathname) {
  if (pathname === '/v1/support/tickets' && method === 'GET') {
    return {kind: 'list', path: routes.get('GET /v1/support/tickets')};
  }
  if (pathname === '/v1/support/tickets' && method === 'POST') {
    return {kind: 'create', path: 'support_tickets'};
  }
  if (pathname === '/v1/admin/support/tickets' && method === 'GET') {
    return {kind: 'admin_list', path: routes.get('GET /v1/admin/support/tickets')};
  }
  const match = new RegExp('^/v1/admin/support/tickets/([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$', 'i').exec(pathname);
  if (match && method === 'PATCH') {
    return {kind: 'update', path: 'support_tickets?id=eq.' + encodeURIComponent(match[1])};
  }
  return null;
}

function matchNotificationRoute(method, pathname) {
  if (pathname === '/v1/notifications' && method === 'GET') {
    return {kind: 'list', path: routes.get('GET /v1/notifications')};
  }
  const match = new RegExp('^/v1/notifications/([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$', 'i').exec(pathname);
  if (match && method === 'PATCH') {
    return {kind: 'mark_read', path: 'notifications?id=eq.' + encodeURIComponent(match[1])};
  }
  return null;
}

const ADMIN_API_HOSTS = new Set([
  'cambodia-trip-booking-production-api.onrender.com',
  'cambodia-trip-booking-staging-api.onrender.com',
]);

function validAdminApiOrigin(value) {
  if (typeof value !== 'string') return null;
  try {
    const url = new URL(value);
    if (url.protocol !== 'https:' ||
        !ADMIN_API_HOSTS.has(url.hostname) ||
        url.port || url.pathname !== '/' || url.search || url.hash ||
        url.username || url.password) return null;
    return url;
  } catch {
    return null;
  }
}

function getJwtSubject(authorization) {
  const token = authorization?.startsWith('Bearer ') ? authorization.slice(7) : '';
  const payload = token.split('.')[1];
  if (!payload) return null;
  try {
    const normalized = payload.replace(/-/g, '+').replace(/_/g, '/');
    const padded = normalized.padEnd(Math.ceil(normalized.length / 4) * 4, '=');
    const bytes = Uint8Array.from(atob(padded), character => character.charCodeAt(0));
    const claims = JSON.parse(new TextDecoder().decode(bytes));
    return typeof claims.sub === 'string' &&
      /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(claims.sub)
      ? claims.sub
      : null;
  } catch {
    return null;
  }
}

function validSupabaseConfig(env) {
  if (!env.SUPABASE_URL || !env.SUPABASE_PUBLISHABLE_KEY?.startsWith('sb_publishable_')) return null;
  try {
    const base = new URL(env.SUPABASE_URL);
    const suffix = '.supabase.co';
    const projectHost = base.hostname.endsWith(suffix)
      ? base.hostname.slice(0, -suffix.length)
      : '';
    if (base.protocol !== 'https:' || !/^[a-z0-9]+$/.test(projectHost) ||
        base.pathname !== '/' || base.search || base.hash) return null;
    return {base, key: env.SUPABASE_PUBLISHABLE_KEY};
  } catch {
    return null;
  }
}

function response(status, body, method, requestId, route, corsHeaders) {
  console.info(JSON.stringify({id: requestId, code: status, route}));
  const headers = new Headers({
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Content-Type-Options': 'nosniff',
    'X-Request-ID': requestId,
    'Content-Security-Policy': "default-src 'none'; frame-ancestors 'none'",
    'Strict-Transport-Security': 'max-age=31536000',
    'Vary': 'Origin',
  });
  if (corsHeaders) {
    for (const [name, value] of Object.entries(corsHeaders)) headers.set(name, value);
  }
  return new Response(method === 'HEAD' || status === 204 ? null : JSON.stringify(body), {
    status,
    headers,
  });
}

async function readJsonBody(request, maxLength) {
  if (request.headers.get('content-type')?.split(';')[0] !== 'application/json') throw Error();
  const contentLength = Number(request.headers.get('content-length') || 0);
  if (contentLength > maxLength) throw Error();
  const text = await request.text();
  if (new TextEncoder().encode(text).byteLength > maxLength) throw Error();
  const data = JSON.parse(text);
  if (!plainObject(data)) throw Error();
  return data;
}

export async function handleRequest(request, env, upstream = fetch, adminUpstream = fetch) {
  const requestId = crypto.randomUUID();
  const originalMethod = request.method;
  const method = originalMethod === 'HEAD' ? 'GET' : originalMethod;
  let pathname;
  try {
    pathname = new URL(request.url).pathname;
  } catch {
    pathname = '';
  }
  let normalizedPath = pathname;
  while (normalizedPath.length > 1 && normalizedPath.endsWith('/')) {
    normalizedPath = normalizedPath.slice(0, -1);
  }
  const route = method + ' ' + normalizedPath;
  const catalog = matchCatalogRoute(method, normalizedPath);
  const favorite = matchFavoriteRoute(method, normalizedPath);
  const supportTicket = matchSupportTicketRoute(method, normalizedPath);
  const notification = matchNotificationRoute(method, normalizedPath);
  const adminCustomerProxy = normalizedPath === '/v1/admin/customers' && ['GET', 'POST'].includes(method);
  const path = routes.get(route) ?? catalog?.path ?? favorite?.path ?? supportTicket?.path ?? notification?.path ?? (adminCustomerProxy ? 'admin_customer_proxy' : undefined);
  const corsHeaders = {};
  const origin = request.headers.get('origin');
  if (origin) {
    if (!env.WEB_ORIGIN || env.WEB_ORIGIN !== origin) {
      return response(403, {error: 'Origin denied'}, originalMethod, requestId, normalizedPath, null);
    }
    corsHeaders['Access-Control-Allow-Origin'] = env.WEB_ORIGIN;
    corsHeaders['Access-Control-Allow-Headers'] = 'Authorization, Content-Type';
    corsHeaders['Access-Control-Allow-Methods'] = 'GET, POST, PATCH, DELETE, HEAD, OPTIONS';
    if (method === 'OPTIONS') {
      return response(204, null, originalMethod, requestId, normalizedPath, corsHeaders);
    }
  }

  if (method === 'GET' && normalizedPath === '/') {
    return response(200, {
      service: 'Cambodia Trip Booking API',
      status: 'online',
      health: '/health/live',
    }, originalMethod, requestId, 'root', corsHeaders);
  }
  if (route === 'GET /health/live') {
    return response(200, {status: 'alive'}, originalMethod, requestId, normalizedPath, corsHeaders);
  }
  if (normalizedPath === '/health/diagnostics' && env.DEPLOYMENT_ENVIRONMENT === 'staging') {
    const limiter = env.API_RATE_LIMITER;
    const clientIp = request.headers.get('cf-connecting-ip');
    let rateLimitOk = false;
    if (limiter && typeof limiter.limit === 'function' && clientIp) {
      try {
        const result = await limiter.limit({key: 'diagnostic:' + clientIp});
        rateLimitOk = typeof result?.success === 'boolean';
      } catch {
        rateLimitOk = false;
      }
    }
    const config = validSupabaseConfig(env);
    let routeProbeStatus = 0;
    let routeProbeJson = false;
    let routeProbeIsArray = false;
    let routeProbeContentType = '';
    const routePath = routes.get('GET /v1/trips');
    if (config && routePath) {
      try {
        const probe = await upstream(new URL('/rest/v1/' + routePath, config.base), {
          headers: {apikey: config.key, 'Content-Type': 'application/json'},
          signal: AbortSignal.timeout(5000),
        });
        routeProbeStatus = probe.status;
        routeProbeContentType = probe.headers.get('content-type') || '';
        const probeText = await probe.text();
        try {
          const parsed = JSON.parse(probeText);
          routeProbeJson = true;
          routeProbeIsArray = Array.isArray(parsed);
        } catch {
          routeProbeJson = false;
        }
      } catch {
        routeProbeStatus = 0;
      }
    }
    return response(200, {
      hasApiRateLimiter: Boolean(limiter),
      hasLimitFunction: typeof limiter?.limit === 'function',
      hasClientIp: Boolean(clientIp),
      rateLimitOk,
      supabaseConfigValid: Boolean(config),
      routePathPresent: Boolean(routePath),
      routeProbeStatus,
      routeProbeJson,
      routeProbeIsArray,
      routeProbeContentType,
    }, originalMethod, requestId, normalizedPath, corsHeaders);
  }
  if (!path) {
    return response(404, {error: 'Unknown route'}, originalMethod, requestId, normalizedPath || 'other', corsHeaders);
  }

  // Cloudflare Rate Limiting bindings are approximate per location, but
  // provide a useful per-IP abuse barrier. Missing bindings fail closed.
  const authSensitiveRoute = [
    'POST /v1/login',
    'POST /v1/register',
    'POST /v1/refresh',
    'POST /v1/password/recovery',
    'POST /v1/password/update',
  ].includes(route);
  const limiter = authSensitiveRoute ? env.AUTH_RATE_LIMITER : env.API_RATE_LIMITER;
  const clientIp = request.headers.get('cf-connecting-ip');
  if (!limiter || typeof limiter.limit !== 'function' || !clientIp) {
    return response(503, {error: 'Service unavailable', ...(env.DEPLOYMENT_ENVIRONMENT === 'staging' ? {code: 'rate_limit_binding_missing'} : {})}, originalMethod, requestId, normalizedPath, corsHeaders);
  }
  try {
    const {success} = await limiter.limit({
      key: (authSensitiveRoute ? 'auth:' : 'api:') + clientIp,
    });
    if (!success) {
      return response(429, {error: 'Rate limit exceeded'}, originalMethod, requestId, normalizedPath, corsHeaders);
    }
  } catch {
    return response(503, {error: 'Service unavailable', ...(env.DEPLOYMENT_ENVIRONMENT === 'staging' ? {code: 'rate_limit_binding_error'} : {})}, originalMethod, requestId, normalizedPath, corsHeaders);
  }

  const config = validSupabaseConfig(env);
  if (!config) {
    return response(503, {error: 'Service unavailable', ...(env.DEPLOYMENT_ENVIRONMENT === 'staging' ? {code: 'supabase_config_invalid'} : {})}, originalMethod, requestId, normalizedPath, corsHeaders);
  }
  const {base, key} = config;
  const login = normalizedPath === '/v1/login';
  const register = normalizedPath === '/v1/register';
  const refresh = normalizedPath === '/v1/refresh';
  const logout = normalizedPath === '/v1/logout';
  const recovery = normalizedPath === '/v1/password/recovery';
  const passwordUpdate = normalizedPath === '/v1/password/update';
  const headers = {apikey: key, 'Content-Type': 'application/json'};

  if (!login && !register && !refresh && !recovery &&
      (['POST', 'PATCH', 'PUT', 'DELETE'].includes(method) ||
       ['/v1/profile', '/v1/bookings', '/v1/favorites', '/v1/me/role', '/v1/support/tickets', '/v1/notifications'].includes(normalizedPath) ||
       normalizedPath.startsWith('/v1/admin/'))) {
    const token = request.headers.get('authorization');
    const bearer = token?.startsWith('Bearer ') ? token.slice(7) : '';
    const parts = bearer.split('.');
    if (parts.length !== 3 || parts.some(part => !/^[A-Za-z0-9_-]+$/.test(part))) {
      return response(401, {error: 'Sign in required'}, originalMethod, requestId, normalizedPath, corsHeaders);
    }
    headers.Authorization = token;
  }

  let body;
  if (['POST', 'PATCH', 'PUT'].includes(method) && !logout) {
    try {
      const data = await readJsonBody(request, catalog ? 65536 : 16384);
      if (catalog && !validCatalogPayload(catalog.resource, method, data)) throw Error();
      if (favorite?.kind === 'create') {
        if (!validFavoritePayload(data)) throw Error();
        const subject = getJwtSubject(request.headers.get('authorization'));
        if (!subject) return response(401, {error: 'Sign in required'}, originalMethod, requestId, normalizedPath, corsHeaders);
        data.user_id = subject;
      }
      if (supportTicket?.kind === 'create') {
        if (Object.keys(data).some(key => !['subject', 'message'].includes(key)) ||
            !validText(data.subject, 160, 5) || !validText(data.message, 5000, 10)) throw Error();
        const subject = getJwtSubject(request.headers.get('authorization'));
        if (!subject) return response(401, {error: 'Sign in required'}, originalMethod, requestId, normalizedPath, corsHeaders);
        data.subject = data.subject.trim();
        data.message = data.message.trim();
        data.user_id = subject;
      }
      if (supportTicket?.kind === 'update') {
        const keys = Object.keys(data);
        if (!keys.length || keys.some(key => !['status', 'admin_reply'].includes(key)) ||
            (Object.hasOwn(data, 'status') && !['open', 'in_progress', 'resolved'].includes(data.status)) ||
            (Object.hasOwn(data, 'admin_reply') && !validText(data.admin_reply, 4000))) throw Error();
        if (Object.hasOwn(data, 'admin_reply')) data.admin_reply = data.admin_reply.trim();
        data.updated_at = new Date().toISOString();
      }
      if (notification?.kind === 'mark_read') {
        if (Object.keys(data).length !== 1 || data.read !== true) throw Error();
        data.read_at = new Date().toISOString();
        delete data.read;
      }
      if (catalog && method === 'PATCH') data.updated_at = new Date().toISOString();
      if ((login || register || recovery) &&
          (typeof data.email !== 'string' || data.email.trim().length < 3 || data.email.length > 254)) throw Error();
      if ((login || register) &&
          (typeof data.password !== 'string' || data.password.length < 1 || data.password.length > 1024)) throw Error();
      if (passwordUpdate &&
          (typeof data.password !== 'string' || data.password.length < 8 || data.password.length > 1024)) throw Error();
      if (register &&
          (typeof data.fullName !== 'string' || data.fullName.trim().length < 2 || data.fullName.length > 120)) throw Error();
      if (refresh &&
          (typeof data.refresh_token !== 'string' || data.refresh_token.length < 20 || data.refresh_token.length > 4096)) throw Error();
      body = JSON.stringify(login
        ? {email: data.email, password: data.password}
        : register
          ? {email: data.email, password: data.password, data: {full_name: data.fullName.trim()}}
          : recovery
            ? {email: data.email.trim()}
            : passwordUpdate
              ? {password: data.password}
              : data);
    } catch {
      return response(400, {error: 'Invalid input'}, originalMethod, requestId, normalizedPath, corsHeaders);
    }
  }

  if ((catalog && ['POST', 'PATCH', 'DELETE'].includes(method)) ||
      (favorite && ['POST', 'DELETE'].includes(method)) ||
      (supportTicket && ['POST', 'PATCH'].includes(method)) || notification?.kind === 'mark_read') {
    headers.Prefer = 'return=representation';
  }

  if (adminCustomerProxy) {
    const adminOrigin = validAdminApiOrigin(env.ADMIN_API_ORIGIN);
    if (!adminOrigin) {
      return response(503, {error: 'Service unavailable'}, originalMethod, requestId, normalizedPath, corsHeaders);
    }
    try {
      const proxyHeaders = new Headers({
        Authorization: request.headers.get('authorization'),
      });
      if (origin) proxyHeaders.set('Origin', origin);
      if (method === 'POST') proxyHeaders.set('Content-Type', 'application/json');
      const result = await adminUpstream(new URL('/v1/admin/customers', adminOrigin), {
        method,
        headers: proxyHeaders,
        body: method === 'POST' ? body : undefined,
        redirect: 'manual',
        signal: AbortSignal.timeout(12000),
      });
      if (result.status === 204) {
        return response(204, null, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      let data;
      try {
        data = await result.json();
      } catch {
        return response(503, {error: 'Service unavailable'}, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      if (!result.ok) {
        const status = [400, 401, 403, 404, 409, 422, 429].includes(result.status)
          ? result.status
          : 503;
        return response(status, data, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      return response(result.status, data, originalMethod, requestId, normalizedPath, corsHeaders);
    } catch {
      return response(503, {error: 'Service unavailable'}, originalMethod, requestId, normalizedPath, corsHeaders);
    }
  }

  try {
    const url = new URL((login || register || refresh || logout || recovery || passwordUpdate
      ? '/auth/v1/' : '/rest/v1/') + path, base);
    if (register) {
      if (!env.WEB_ORIGIN) {
        return response(503, {error: 'Account registration is not configured'}, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      url.searchParams.set('redirect_to', env.WEB_ORIGIN + '/auth/sign-in');
    }
    if (recovery) {
      if (!env.WEB_ORIGIN) {
        return response(503, {error: 'Password recovery is not configured'}, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      url.searchParams.set('redirect_to', env.WEB_ORIGIN + '/auth/reset-password');
    }
    if (method === 'GET' && normalizedPath === '/v1/profile') {
      const subject = getJwtSubject(request.headers.get('authorization'));
      if (!subject) {
        return response(401, {error: 'Sign in required'}, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      url.searchParams.set('id', 'eq.' + subject);
    }
    const upstreamMethod = passwordUpdate ? 'PUT' : method;
    const result = await upstream(url, {
      method: upstreamMethod,
      headers,
      body,
      redirect: 'manual',
      signal: AbortSignal.timeout(7000),
    });
    if (!result.ok) {
      const status = [400, 401, 403, 409, 422, 429].includes(result.status) ? result.status : 503;
      return response(status, {error: 'Request unsuccessful', ...(env.DEPLOYMENT_ENVIRONMENT === 'staging' ? {code: 'supabase_upstream_error', upstreamStatus: result.status} : {})}, originalMethod, requestId, normalizedPath, corsHeaders);
    }
    if (logout || path === 'rpc/save_traveller') {
      return response(204, null, originalMethod, requestId, normalizedPath, corsHeaders);
    }
    const data = await result.json();
    if (catalog || favorite || supportTicket || notification) {
      if (!Array.isArray(data)) throw Error();
      if (method !== 'GET' && data.length === 0) {
        return response(404, {error: 'Record not found'}, originalMethod, requestId, normalizedPath, corsHeaders);
      }
      if (supportTicket?.kind === 'create') {
        if (data.length !== 1) throw Error();
        return response(201, data[0], originalMethod, requestId, normalizedPath, corsHeaders);
      }
      return response(method === 'POST' ? 201 : 200, data, originalMethod, requestId, normalizedPath, corsHeaders);
    }
    if (login || register || refresh) {
      if (!data.access_token) {
        if (register) {
          return response(202, {requires_email_confirmation: true}, originalMethod, requestId, normalizedPath, corsHeaders);
        }
        throw Error();
      }
      return response(200, {
        access_token: data.access_token,
        refresh_token: data.refresh_token ?? null,
      }, originalMethod, requestId, normalizedPath, corsHeaders);
    }
    if (method === 'GET' && !Array.isArray(data) && normalizedPath !== '/v1/me/role') throw Error();
    return response(200, normalizedPath === '/health/ready' ? {status: 'ready'} : data,
      originalMethod, requestId, normalizedPath, corsHeaders);
  } catch (error) {
    const detail = error instanceof Error ? error.message.slice(0, 160) : 'unknown';
    return response(503, {error: 'Service unavailable', ...(env.DEPLOYMENT_ENVIRONMENT === 'staging' ? {code: 'worker_internal_error', detail} : {})}, originalMethod, requestId, normalizedPath, corsHeaders);
  }
}

export default {
  fetch(request, env) {
    return handleRequest(request, env);
  },
};
