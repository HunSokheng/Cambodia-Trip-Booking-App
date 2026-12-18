import { createServer } from 'node:http';
import { randomUUID } from 'node:crypto';

const { SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY: key, WEB_ORIGIN } = process.env;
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
  ['GET /v1/admin/bookings', 'booking_requests?order=created_at.desc'],
  ['POST /v1/bookings', 'rpc/request_trip'],
  ['POST /v1/bookings/payment', 'rpc/submit_aba_payment'],
  ['POST /v1/admin/bookings/payment', 'rpc/admin_review_payment'],
  ['POST /v1/bookings/cancel', 'rpc/cancel_trip_request'],
  ['POST /v1/login', 'token?grant_type=password'],
  ['POST /v1/register', 'signup'],
  ['POST /v1/refresh', 'token?grant_type=refresh_token'],
  ['POST /v1/logout', 'logout?scope=local'],
]);

async function readBody(req) {
  if (req.headers['content-type']?.split(';')[0] !== 'application/json') throw Error();
  let length = 0;
  const chunks = [];
  for await (const chunk of req) {
    length += chunk.length;
    if (length > 16384) throw Error();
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
    const path = routes.get(route);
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
      if (!WEB_ORIGIN || WEB_ORIGIN !== req.headers.origin) return send(403,{error:'Origin denied'});
      res.setHeader('Access-Control-Allow-Origin', WEB_ORIGIN);
      res.setHeader('Access-Control-Allow-Headers','Authorization, Content-Type');
      res.setHeader('Access-Control-Allow-Methods','GET, POST, HEAD');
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
    const headers = {apikey:key, 'Content-Type':'application/json'};
    if (!login && !register && !refresh && (method === 'POST' || ['/v1/profile','/v1/bookings','/v1/me/role'].includes(normalizedPath) || normalizedPath.startsWith('/v1/admin/'))) {
      const token = req.headers.authorization;
      const bearer = token?.startsWith('Bearer ') ? token.slice(7) : '';
      const parts = bearer.split('.');
      if (parts.length !== 3 || parts.some(part => !/^[A-Za-z0-9_-]+$/.test(part))) {
        return send(401,{error:'Sign in required'});
      }
      headers.Authorization = token;
    }
    let body;
    if (method === 'POST' && !logout) {
      try {
        const data = await readBody(req);
        if ((login || register) && (typeof data.email !== 'string' || typeof data.password !== 'string')) throw Error();
        if (register && (typeof data.fullName !== 'string' || data.fullName.trim().length < 2 || data.fullName.length > 120)) throw Error();
        if (refresh && (typeof data.refresh_token !== 'string' || data.refresh_token.length < 20 || data.refresh_token.length > 4096)) throw Error();
        body = JSON.stringify(login ? {email:data.email,password:data.password} : register ? {email:data.email,password:data.password,data:{full_name:data.fullName.trim()}} : data);
      } catch { return send(400,{error:'Invalid input'}); }
    }
    try {
      const url = new URL((login || register || refresh || logout ? '/auth/v1/' : '/rest/v1/') + path, base);
      const response = await upstream(url,{method,headers,body,redirect:'error',signal:AbortSignal.timeout(7000)});
      if (!response.ok) {
        const code = [400,401,403,409,422,429].includes(response.status) ? response.status : 503;
        return send(code,{error:'Request unsuccessful'});
      }
      if (logout || path === 'rpc/save_traveller') return send(204);
      const data = await response.json();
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
