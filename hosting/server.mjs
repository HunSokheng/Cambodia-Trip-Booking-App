import { createServer } from 'node:http';
import { randomUUID } from 'node:crypto';

const { SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY: key, SUPABASE_SERVICE_ROLE_KEY: serviceRoleKey, WEB_ORIGIN, WEB_ORIGINS } = process.env;
const allowedWebOrigins = new Set([
  WEB_ORIGIN,
  ...(WEB_ORIGINS ?? '').split(',').map(origin => origin.trim()),
].filter(Boolean));
if (!SUPABASE_URL) {
  throw new Error('Missing required environment variable: SUPABASE_URL');
}
let base;
try {
  base = new URL(SUPABASE_URL);
} catch {
  throw new Error('SUPABASE_URL must be a valid HTTPS Supabase project URL');
}
const hostnameSuffix = '.supabase.co';
const projectHost = base.hostname.endsWith(hostnameSuffix)
  ? base.hostname.slice(0, -hostnameSuffix.length)
  : '';
if (base.protocol !== 'https:' || !/^[a-z0-9]+$/.test(projectHost) || base.pathname !== '/' || base.search || base.hash || !key?.startsWith('sb_publishable_')) {
  throw new Error('Configure a valid SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY');
}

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
  ['GET /v1/admin/customers', 'rpc/admin_list_customers'],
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
  const match = new RegExp('^/v1/admin/(destinations|trips)(?:/([a-z0-9][a-z0-9_-]{0,79}))?').exec(pathname);
  if (!match || match[0] !== pathname) return null;
  const [, resource, id] = match;
  if (!id && method === 'GET') {
    return {
      resource,
      path: resource === 'trips'
        ? 'trips?select=*,destinations(id,name,province)&order=id.asc'
        : 'destinations?order=name.asc',
    };
  }
  if (!id && method === 'POST') return {resource, path:resource};
  if (id && method === 'PATCH') return {resource, id, path:resource + '?id=eq.' + encodeURIComponent(id)};
  if (id && method === 'DELETE') return {resource, id, path:resource + '?id=eq.' + encodeURIComponent(id)};
  return null;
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

function getJwtSubject(authorization) {
  const token = authorization?.startsWith('Bearer ') ? authorization.slice(7) : '';
  const payload = token.split('.')[1];
  if (!payload) return null;

  try {
    const claims = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    return typeof claims.sub === 'string' &&
      /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(claims.sub)
      ? claims.sub
      : null;
  } catch {
    return null;
  }
}

async function readBody(req, maxLength = 16384) {
  if (req.headers['content-type']?.split(';')[0] !== 'application/json') throw Error();
  let length = 0;
  const chunks = [];
  for await (const chunk of req) {
    length += chunk.length;
    if (length > maxLength) throw Error();
    chunks.push(chunk);
  }
  const data = JSON.parse(Buffer.concat(chunks).toString());
  if (!data || typeof data !== 'object' || Array.isArray(data)) throw Error();
  return data;
}

export function api(upstream = fetch) {
  return createServer({requestTimeout: 15000, headersTimeout: 10000}, async (req, res) => {
    const id = randomUUID();
    const method = req.method === 'HEAD' ? 'GET' : req.method;
    let pathname;
    try {
      pathname = new URL(req.url, 'http://localhost').pathname;
    } catch {
      pathname = '';
    }
    // Match by pathname so harmless query strings and trailing slashes do
    // not turn valid API requests into false 404 responses.
    let normalizedPath = pathname;
    while (normalizedPath.length > 1 && normalizedPath.endsWith('/')) {
      normalizedPath = normalizedPath.slice(0, -1);
    }
    const route = method + ' ' + normalizedPath;
    const catalog = matchCatalogRoute(method, normalizedPath);
    const favorite = matchFavoriteRoute(method, normalizedPath);
    const supportTicket = matchSupportTicketRoute(method, normalizedPath);
    const notification = matchNotificationRoute(method, normalizedPath);
    const adminCustomerCreate = method === 'POST' && normalizedPath === '/v1/admin/customers';
    const path = routes.get(route) ?? catalog?.path ?? favorite?.path ?? supportTicket?.path ?? notification?.path ?? (adminCustomerCreate ? 'admin_customer_create' : undefined);
    function send(code, body) {
      console.info(JSON.stringify({id, code, route: path ? route : normalizedPath === '/' ? 'root' : 'other'}));
      res.writeHead(code, {
        'Content-Type':'application/json', 'Cache-Control':'no-store',
        'X-Content-Type-Options':'nosniff', 'X-Request-ID':id,
        'Content-Security-Policy':"default-src 'none'; frame-ancestors 'none'",
        'Strict-Transport-Security':'max-age=31536000', Vary:'Origin',
      });
      res.end(method === 'HEAD' || code === 204 ? undefined : JSON.stringify(body));
    }
    if (req.headers.origin) {
      const requestOrigin = req.headers.origin;
      if (!allowedWebOrigins.has(requestOrigin)) return send(403,{error:'Origin denied'});
      res.setHeader('Access-Control-Allow-Origin', requestOrigin);
      res.setHeader('Access-Control-Allow-Headers','Authorization, Content-Type');
      res.setHeader('Access-Control-Allow-Methods','GET, POST, PATCH, DELETE, HEAD, OPTIONS');
      if (method === 'OPTIONS') return send(204);
    }
    if (method === 'GET' && normalizedPath === '/') {
      return send(200, {
        service: 'Cambodia Trip Booking API',
        status: 'online',
        health: '/health/live',
      });
    }
    if (route === 'GET /health/live') return send(200,{status:'alive'});
    if (!path) return send(404,{error:'Unknown route'});
    const login = normalizedPath === '/v1/login';
    const register = normalizedPath === '/v1/register';
    const refresh = normalizedPath === '/v1/refresh';
    const logout = normalizedPath === '/v1/logout';
    const recovery = normalizedPath === '/v1/password/recovery';
    const passwordUpdate = normalizedPath === '/v1/password/update';
    const headers = {apikey:key, 'Content-Type':'application/json'};
    if (!login && !register && !refresh && !recovery && (['POST','PATCH','PUT','DELETE'].includes(method) || ['/v1/profile','/v1/bookings','/v1/favorites','/v1/me/role'].includes(normalizedPath) || normalizedPath.startsWith('/v1/admin/'))) {
      const token = req.headers.authorization;
      const bearer = token?.startsWith('Bearer ') ? token.slice(7) : '';
      const parts = bearer.split('.');
      if (parts.length !== 3 || parts.some(part => !/^[A-Za-z0-9_-]+$/.test(part))) {
        return send(401,{error:'Sign in required'});
      }
      headers.Authorization = token;
    }
    let body;
    let favoriteUserId;
    let supportUserId;
    let adminCustomerInput;
    if (['POST','PATCH','PUT'].includes(method) && !logout) {
      try {
        const data = await readBody(req, catalog ? 65536 : 16384);
        if (catalog && !validCatalogPayload(catalog.resource, method, data)) throw Error();
        if (adminCustomerCreate) {
          const allowedFields = new Set(['email', 'fullName', 'phone', 'homeCountry']);
          const email = typeof data.email === 'string' ? data.email.trim().toLowerCase() : '';
          const fullName = typeof data.fullName === 'string' ? data.fullName.trim() : '';
          const phone = data.phone === undefined ? '' : data.phone;
          const homeCountry = data.homeCountry === undefined ? '' : data.homeCountry;
          if (Object.keys(data).some(field => !allowedFields.has(field)) ||
              !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254 ||
              !validText(fullName, 120, 2) ||
              !validText(phone, 32) ||
              !validText(homeCountry, 100)) throw Error();
          adminCustomerInput = {email, fullName, phone:phone.trim(), homeCountry:homeCountry.trim()};
        }
        if (favorite?.kind === 'create') {
          const hasDestination = Object.hasOwn(data, 'destination_id');
          const hasTrip = Object.hasOwn(data, 'trip_id');
          const target = hasDestination ? data.destination_id : data.trip_id;
          if (Object.keys(data).length !== 1 || hasDestination === hasTrip || !catalogSlug(target)) throw Error();
          // Supabase validates the bearer token and RLS enforces auth.uid(); this ID is only a candidate owner.
          favoriteUserId = getJwtSubject(req.headers.authorization);
          if (!favoriteUserId) return send(401,{error:'Sign in required'});
        }
        if (supportTicket?.kind === 'create') {
          if (Object.keys(data).some(field => !['subject', 'message'].includes(field)) ||
              !validText(data.subject, 160, 5) || !validText(data.message, 5000, 10)) throw Error();
          supportUserId = getJwtSubject(req.headers.authorization);
          if (!supportUserId) return send(401,{error:'Sign in required'});
          data.subject = data.subject.trim();
          data.message = data.message.trim();
          data.user_id = supportUserId;
        }
        if (supportTicket?.kind === 'update') {
          const fields = Object.keys(data);
          if (!fields.length || fields.some(field => !['status', 'admin_reply'].includes(field)) ||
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
        if ((login || register || recovery) && (typeof data.email !== 'string' || data.email.trim().length < 3 || data.email.length > 254)) throw Error();
        if ((login || register) && (typeof data.password !== 'string' || data.password.length < 1 || data.password.length > 1024)) throw Error();
        if (passwordUpdate && (typeof data.password !== 'string' || data.password.length < 8 || data.password.length > 1024)) throw Error();
        if (register && (typeof data.fullName !== 'string' || data.fullName.trim().length < 2 || data.fullName.length > 120)) throw Error();
        if (refresh && (typeof data.refresh_token !== 'string' || data.refresh_token.length < 20 || data.refresh_token.length > 4096)) throw Error();
        body = JSON.stringify(favorite?.kind === 'create' ? {...data,user_id:favoriteUserId} : login ? {email:data.email,password:data.password} : register ? {email:data.email,password:data.password,data:{full_name:data.fullName.trim()}} : recovery ? {email:data.email.trim()} : passwordUpdate ? {password:data.password} : data);
      } catch { return send(400,{error:'Invalid input'}); }
    }
    if ((catalog && ['POST','PATCH','DELETE'].includes(method)) || (favorite && ['POST','DELETE'].includes(method)) || (supportTicket && ['POST','PATCH'].includes(method)) || notification?.kind === 'mark_read') {
      headers.Prefer = 'return=representation';
    }
    try {
      if (adminCustomerCreate) {
        // A valid JWT shape is not proof of identity: ask Supabase to resolve the role
        // using the caller's bearer token before using the server-only Admin API key.
        const roleUrl = new URL('/rest/v1/rpc/current_user_role', base);
        const roleResponse = await upstream(roleUrl, {
          method:'GET', headers, redirect:'error', signal:AbortSignal.timeout(7000),
        });
        if (!roleResponse.ok) {
          const code = roleResponse.status === 401 ? 401 : roleResponse.status === 403 ? 403 : 503;
          return send(code,{error:code === 503 ? 'Service unavailable' : 'Administrator access required'});
        }
        const role = await roleResponse.json();
        if (!['owner','admin','super_admin'].includes(role)) {
          return send(403,{error:'Administrator access required'});
        }
        if (!serviceRoleKey) {
          return send(503,{error:'Customer creation is not configured',code:'ADMIN_CREATE_NOT_CONFIGURED'});
        }

        const adminHeaders = {
          apikey:serviceRoleKey,
          Authorization:'Bearer '+serviceRoleKey,
          'Content-Type':'application/json',
        };
        const inviteUrl = new URL('/auth/v1/invite', base);
        const inviteResponse = await upstream(inviteUrl, {
          method:'POST',
          headers:adminHeaders,
          body:JSON.stringify({email:adminCustomerInput.email,data:{full_name:adminCustomerInput.fullName}}),
          redirect:'error',
          signal:AbortSignal.timeout(7000),
        });
        if (!inviteResponse.ok) {
          if (inviteResponse.status === 429) return send(429,{error:'Too many attempts. Wait a moment and try again.',code:'AUTH_RATE_LIMITED'});
          const code = [400,401,403,409,422].includes(inviteResponse.status)
            ? (inviteResponse.status === 422 ? 409 : inviteResponse.status)
            : 503;
          return send(code,{error:code === 409 ? 'An account with this email may already exist.' : 'Customer invitation failed'});
        }
        const invited = await inviteResponse.json();
        const userId = invited?.id;
        if (typeof userId !== 'string' ||
            !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(userId)) {
          return send(503,{error:'Customer invitation could not be completed'});
        }

        const profileUrl = new URL('/rest/v1/profiles', base);
        profileUrl.searchParams.set('id','eq.'+userId);
        const profileResponse = await upstream(profileUrl, {
          method:'PATCH',
          headers:{...adminHeaders,Prefer:'return=representation'},
          body:JSON.stringify({phone:adminCustomerInput.phone,home_country:adminCustomerInput.homeCountry}),
          redirect:'error',
          signal:AbortSignal.timeout(7000),
        });
        let profiles = [];
        if (profileResponse.ok) {
          profiles = await profileResponse.json();
        }
        if (!profileResponse.ok || !Array.isArray(profiles) || profiles.length !== 1) {
          // Avoid leaving an invited Auth user without the matching profile data.
          const rollbackUrl = new URL('/auth/v1/admin/users/'+encodeURIComponent(userId), base);
          await upstream(rollbackUrl, {
            method:'DELETE', headers:adminHeaders, redirect:'error',
            signal:AbortSignal.timeout(7000),
          }).catch(() => null);
          return send(503,{error:'Customer profile could not be completed'});
        }
        return send(201,profiles[0]);
      }
      const url = new URL((login || register || refresh || logout || recovery || passwordUpdate ? '/auth/v1/' : '/rest/v1/') + path, base);
      if (register) {
        if (!WEB_ORIGIN) return send(503,{error:'Account registration is not configured'});
        url.searchParams.set('redirect_to', WEB_ORIGIN + '/auth/sign-in');
      }
      if (recovery) {
        if (!WEB_ORIGIN) return send(503,{error:'Password recovery is not configured'});
        url.searchParams.set('redirect_to', WEB_ORIGIN + '/auth/reset-password');
      }
      if (method === 'GET' && normalizedPath === '/v1/profile') {
        // Use the JWT subject only to narrow the query; Supabase validates the bearer token upstream.
        const subject = getJwtSubject(req.headers.authorization);
        if (!subject) return send(401,{error:'Sign in required'});
        url.searchParams.set('id','eq.' + subject);
      }
      const upstreamMethod = passwordUpdate ? 'PUT' : method;
      const response = await upstream(url,{method:upstreamMethod,headers,body,redirect:'error',signal:AbortSignal.timeout(7000)});
      if (!response.ok) {
        if (login && response.status === 400) {
          return send(401,{error:'Invalid email or password. Use Forgot password to reset it.',code:'AUTH_INVALID_CREDENTIALS'});
        }
        if (response.status === 429) {
          return send(429,{error:'Too many attempts. Wait a moment and try again.',code:'AUTH_RATE_LIMITED'});
        }
        const code = [400,401,403,409,422].includes(response.status) ? response.status : 503;
        return send(code,{error:'Request unsuccessful'});
      }
      if (logout || path === 'rpc/save_traveller') return send(204);
      const data = await response.json();
      if (favorite) {
        if (!Array.isArray(data)) throw Error();
        if (method !== 'GET' && data.length === 0) return send(404,{error:'Favorite not found'});
        return send(method === 'POST' ? 201 : 200, data);
      }
      if (catalog) {
        if (!Array.isArray(data)) throw Error();
        if (method !== 'GET' && data.length === 0) return send(404,{error:'Record not found'});
        return send(method === 'POST' ? 201 : 200, data);
      }
      if (login || register || refresh) {
        if (!data.access_token) {
          if (register) return send(202,{requires_email_confirmation:true});
          throw Error();
        }
        return send(200,{access_token:data.access_token,refresh_token:data.refresh_token ?? null});
      }
      if (method === 'GET' && !Array.isArray(data) && normalizedPath !== '/v1/me/role') throw Error();
      send(200,normalizedPath === '/health/ready' ? {status:'ready'} : data);
    } catch { send(503,{error:'Service unavailable'}); }
  });
}
, 'i').exec(pathname);
  if (match && method === 'DELETE') {
    return { kind: 'delete', path: 'favorites?id=eq.' + encodeURIComponent(match[1]) };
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
  const match = /^\/v1\/admin\/support\/tickets\/([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/i.exec(pathname);
  if (match && method === 'PATCH') {
    return {kind: 'update', path: 'support_tickets?id=eq.' + encodeURIComponent(match[1])};
  }
  return null;
}

function matchNotificationRoute(method, pathname) {
  if (pathname === '/v1/notifications' && method === 'GET') {
    return {kind: 'list', path: routes.get('GET /v1/notifications')};
  }
  const match = /^\/v1\/notifications\/([0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12})$/i.exec(pathname);
  if (match && method === 'PATCH') {
    return {kind: 'mark_read', path: 'notifications?id=eq.' + encodeURIComponent(match[1])};
  }
  return null;
}
function getJwtSubject(authorization) {
  const token = authorization?.startsWith('Bearer ') ? authorization.slice(7) : '';
  const payload = token.split('.')[1];
  if (!payload) return null;

  try {
    const claims = JSON.parse(Buffer.from(payload, 'base64url').toString('utf8'));
    return typeof claims.sub === 'string' &&
      /^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(claims.sub)
      ? claims.sub
      : null;
  } catch {
    return null;
  }
}

async function readBody(req, maxLength = 16384) {
  if (req.headers['content-type']?.split(';')[0] !== 'application/json') throw Error();
  let length = 0;
  const chunks = [];
  for await (const chunk of req) {
    length += chunk.length;
    if (length > maxLength) throw Error();
    chunks.push(chunk);
  }
  const data = JSON.parse(Buffer.concat(chunks).toString());
  if (!data || typeof data !== 'object' || Array.isArray(data)) throw Error();
  return data;
}

export function api(upstream = fetch) {
  return createServer({requestTimeout: 15000, headersTimeout: 10000}, async (req, res) => {
    const id = randomUUID();
    const method = req.method === 'HEAD' ? 'GET' : req.method;
    let pathname;
    try {
      pathname = new URL(req.url, 'http://localhost').pathname;
    } catch {
      pathname = '';
    }
    // Match by pathname so harmless query strings and trailing slashes do
    // not turn valid API requests into false 404 responses.
    let normalizedPath = pathname;
    while (normalizedPath.length > 1 && normalizedPath.endsWith('/')) {
      normalizedPath = normalizedPath.slice(0, -1);
    }
    const route = method + ' ' + normalizedPath;
    const catalog = matchCatalogRoute(method, normalizedPath);
    const favorite = matchFavoriteRoute(method, normalizedPath);
    const adminCustomerCreate = method === 'POST' && normalizedPath === '/v1/admin/customers';
    const path = routes.get(route) ?? catalog?.path ?? favorite?.path ?? (adminCustomerCreate ? 'admin_customer_create' : undefined);
    function send(code, body) {
      console.info(JSON.stringify({id, code, route: path ? route : normalizedPath === '/' ? 'root' : 'other'}));
      res.writeHead(code, {
        'Content-Type':'application/json', 'Cache-Control':'no-store',
        'X-Content-Type-Options':'nosniff', 'X-Request-ID':id,
        'Content-Security-Policy':"default-src 'none'; frame-ancestors 'none'",
        'Strict-Transport-Security':'max-age=31536000', Vary:'Origin',
      });
      res.end(method === 'HEAD' || code === 204 ? undefined : JSON.stringify(body));
    }
    if (req.headers.origin) {
      const requestOrigin = req.headers.origin;
      if (!allowedWebOrigins.has(requestOrigin)) return send(403,{error:'Origin denied'});
      res.setHeader('Access-Control-Allow-Origin', requestOrigin);
      res.setHeader('Access-Control-Allow-Headers','Authorization, Content-Type');
      res.setHeader('Access-Control-Allow-Methods','GET, POST, PATCH, DELETE, HEAD, OPTIONS');
      if (method === 'OPTIONS') return send(204);
    }
    if (method === 'GET' && normalizedPath === '/') {
      return send(200, {
        service: 'Cambodia Trip Booking API',
        status: 'online',
        health: '/health/live',
      });
    }
    if (route === 'GET /health/live') return send(200,{status:'alive'});
    if (!path) return send(404,{error:'Unknown route'});
    const login = normalizedPath === '/v1/login';
    const register = normalizedPath === '/v1/register';
    const refresh = normalizedPath === '/v1/refresh';
    const logout = normalizedPath === '/v1/logout';
    const recovery = normalizedPath === '/v1/password/recovery';
    const passwordUpdate = normalizedPath === '/v1/password/update';
    const headers = {apikey:key, 'Content-Type':'application/json'};
    if (!login && !register && !refresh && !recovery && (['POST','PATCH','PUT','DELETE'].includes(method) || ['/v1/profile','/v1/bookings','/v1/favorites','/v1/me/role'].includes(normalizedPath) || normalizedPath.startsWith('/v1/admin/'))) {
      const token = req.headers.authorization;
      const bearer = token?.startsWith('Bearer ') ? token.slice(7) : '';
      const parts = bearer.split('.');
      if (parts.length !== 3 || parts.some(part => !/^[A-Za-z0-9_-]+$/.test(part))) {
        return send(401,{error:'Sign in required'});
      }
      headers.Authorization = token;
    }
    let body;
    let favoriteUserId;
    let adminCustomerInput;
    if (['POST','PATCH','PUT'].includes(method) && !logout) {
      try {
        const data = await readBody(req, catalog ? 65536 : 16384);
        if (catalog && !validCatalogPayload(catalog.resource, method, data)) throw Error();
        if (adminCustomerCreate) {
          const allowedFields = new Set(['email', 'fullName', 'phone', 'homeCountry']);
          const email = typeof data.email === 'string' ? data.email.trim().toLowerCase() : '';
          const fullName = typeof data.fullName === 'string' ? data.fullName.trim() : '';
          const phone = data.phone === undefined ? '' : data.phone;
          const homeCountry = data.homeCountry === undefined ? '' : data.homeCountry;
          if (Object.keys(data).some(field => !allowedFields.has(field)) ||
              !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email) || email.length > 254 ||
              !validText(fullName, 120, 2) ||
              !validText(phone, 32) ||
              !validText(homeCountry, 100)) throw Error();
          adminCustomerInput = {email, fullName, phone:phone.trim(), homeCountry:homeCountry.trim()};
        }
        if (favorite?.kind === 'create') {
          const hasDestination = Object.hasOwn(data, 'destination_id');
          const hasTrip = Object.hasOwn(data, 'trip_id');
          const target = hasDestination ? data.destination_id : data.trip_id;
          if (Object.keys(data).length !== 1 || hasDestination === hasTrip || !catalogSlug(target)) throw Error();
          // Supabase validates the bearer token and RLS enforces auth.uid(); this ID is only a candidate owner.
          favoriteUserId = getJwtSubject(req.headers.authorization);
          if (!favoriteUserId) return send(401,{error:'Sign in required'});
        }
        if (catalog && method === 'PATCH') data.updated_at = new Date().toISOString();
        if ((login || register || recovery) && (typeof data.email !== 'string' || data.email.trim().length < 3 || data.email.length > 254)) throw Error();
        if ((login || register) && (typeof data.password !== 'string' || data.password.length < 1 || data.password.length > 1024)) throw Error();
        if (passwordUpdate && (typeof data.password !== 'string' || data.password.length < 8 || data.password.length > 1024)) throw Error();
        if (register && (typeof data.fullName !== 'string' || data.fullName.trim().length < 2 || data.fullName.length > 120)) throw Error();
        if (refresh && (typeof data.refresh_token !== 'string' || data.refresh_token.length < 20 || data.refresh_token.length > 4096)) throw Error();
        body = JSON.stringify(favorite?.kind === 'create' ? {...data,user_id:favoriteUserId} : login ? {email:data.email,password:data.password} : register ? {email:data.email,password:data.password,data:{full_name:data.fullName.trim()}} : recovery ? {email:data.email.trim()} : passwordUpdate ? {password:data.password} : data);
      } catch { return send(400,{error:'Invalid input'}); }
    }
    if ((catalog && ['POST','PATCH','DELETE'].includes(method)) || (favorite && ['POST','DELETE'].includes(method))) {
      headers.Prefer = 'return=representation';
    }
    try {
      if (adminCustomerCreate) {
        // A valid JWT shape is not proof of identity: ask Supabase to resolve the role
        // using the caller's bearer token before using the server-only Admin API key.
        const roleUrl = new URL('/rest/v1/rpc/current_user_role', base);
        const roleResponse = await upstream(roleUrl, {
          method:'GET', headers, redirect:'error', signal:AbortSignal.timeout(7000),
        });
        if (!roleResponse.ok) {
          const code = roleResponse.status === 401 ? 401 : roleResponse.status === 403 ? 403 : 503;
          return send(code,{error:code === 503 ? 'Service unavailable' : 'Administrator access required'});
        }
        const role = await roleResponse.json();
        if (!['owner','admin','super_admin'].includes(role)) {
          return send(403,{error:'Administrator access required'});
        }
        if (!serviceRoleKey) {
          return send(503,{error:'Customer creation is not configured',code:'ADMIN_CREATE_NOT_CONFIGURED'});
        }

        const adminHeaders = {
          apikey:serviceRoleKey,
          Authorization:'Bearer '+serviceRoleKey,
          'Content-Type':'application/json',
        };
        const inviteUrl = new URL('/auth/v1/invite', base);
        const inviteResponse = await upstream(inviteUrl, {
          method:'POST',
          headers:adminHeaders,
          body:JSON.stringify({email:adminCustomerInput.email,data:{full_name:adminCustomerInput.fullName}}),
          redirect:'error',
          signal:AbortSignal.timeout(7000),
        });
        if (!inviteResponse.ok) {
          if (inviteResponse.status === 429) return send(429,{error:'Too many attempts. Wait a moment and try again.',code:'AUTH_RATE_LIMITED'});
          const code = [400,401,403,409,422].includes(inviteResponse.status)
            ? (inviteResponse.status === 422 ? 409 : inviteResponse.status)
            : 503;
          return send(code,{error:code === 409 ? 'An account with this email may already exist.' : 'Customer invitation failed'});
        }
        const invited = await inviteResponse.json();
        const userId = invited?.id;
        if (typeof userId !== 'string' ||
            !/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(userId)) {
          return send(503,{error:'Customer invitation could not be completed'});
        }

        const profileUrl = new URL('/rest/v1/profiles', base);
        profileUrl.searchParams.set('id','eq.'+userId);
        const profileResponse = await upstream(profileUrl, {
          method:'PATCH',
          headers:{...adminHeaders,Prefer:'return=representation'},
          body:JSON.stringify({phone:adminCustomerInput.phone,home_country:adminCustomerInput.homeCountry}),
          redirect:'error',
          signal:AbortSignal.timeout(7000),
        });
        let profiles = [];
        if (profileResponse.ok) {
          profiles = await profileResponse.json();
        }
        if (!profileResponse.ok || !Array.isArray(profiles) || profiles.length !== 1) {
          // Avoid leaving an invited Auth user without the matching profile data.
          const rollbackUrl = new URL('/auth/v1/admin/users/'+encodeURIComponent(userId), base);
          await upstream(rollbackUrl, {
            method:'DELETE', headers:adminHeaders, redirect:'error',
            signal:AbortSignal.timeout(7000),
          }).catch(() => null);
          return send(503,{error:'Customer profile could not be completed'});
        }
        return send(201,profiles[0]);
      }
      const url = new URL((login || register || refresh || logout || recovery || passwordUpdate ? '/auth/v1/' : '/rest/v1/') + path, base);
      if (register) {
        if (!WEB_ORIGIN) return send(503,{error:'Account registration is not configured'});
        url.searchParams.set('redirect_to', WEB_ORIGIN + '/auth/sign-in');
      }
      if (recovery) {
        if (!WEB_ORIGIN) return send(503,{error:'Password recovery is not configured'});
        url.searchParams.set('redirect_to', WEB_ORIGIN + '/auth/reset-password');
      }
      if (method === 'GET' && normalizedPath === '/v1/profile') {
        // Use the JWT subject only to narrow the query; Supabase validates the bearer token upstream.
        const subject = getJwtSubject(req.headers.authorization);
        if (!subject) return send(401,{error:'Sign in required'});
        url.searchParams.set('id','eq.' + subject);
      }
      const upstreamMethod = passwordUpdate ? 'PUT' : method;
      const response = await upstream(url,{method:upstreamMethod,headers,body,redirect:'error',signal:AbortSignal.timeout(7000)});
      if (!response.ok) {
        if (login && response.status === 400) {
          return send(401,{error:'Invalid email or password. Use Forgot password to reset it.',code:'AUTH_INVALID_CREDENTIALS'});
        }
        if (response.status === 429) {
          return send(429,{error:'Too many attempts. Wait a moment and try again.',code:'AUTH_RATE_LIMITED'});
        }
        const code = [400,401,403,409,422].includes(response.status) ? response.status : 503;
        return send(code,{error:'Request unsuccessful'});
      }
      if (logout || path === 'rpc/save_traveller') return send(204);
      const data = await response.json();
      if (favorite) {
        if (!Array.isArray(data)) throw Error();
        if (method !== 'GET' && data.length === 0) return send(404,{error:'Favorite not found'});
        return send(method === 'POST' ? 201 : 200, data);
      }
      if (catalog) {
        if (!Array.isArray(data)) throw Error();
        if (method !== 'GET' && data.length === 0) return send(404,{error:'Record not found'});
        return send(method === 'POST' ? 201 : 200, data);
      }
      if (login || register || refresh) {
        if (!data.access_token) {
          if (register) return send(202,{requires_email_confirmation:true});
          throw Error();
        }
        return send(200,{access_token:data.access_token,refresh_token:data.refresh_token ?? null});
      }
      if (method === 'GET' && !Array.isArray(data) && normalizedPath !== '/v1/me/role') throw Error();
      send(200,normalizedPath === '/health/ready' ? {status:'ready'} : data);
    } catch { send(503,{error:'Service unavailable'}); }
  });
}
