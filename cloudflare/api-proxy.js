const API_ORIGIN = 'https://cambodia-trip-booking-production-api.onrender.com';
const WEB_ORIGIN = 'https://cambodia-trip-booking-web-2fqq.onrender.com';

function corsHeaders() {
  return {
    'Access-Control-Allow-Origin': WEB_ORIGIN,
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Allow-Methods': 'GET, POST, PATCH, DELETE, HEAD, OPTIONS',
    'Cache-Control': 'no-store',
    'Vary': 'Origin',
    'X-Content-Type-Options': 'nosniff',
  };
}

export default {
  async fetch(request) {
    const incoming = new URL(request.url);
    const origin = request.headers.get('Origin');

    if (origin && origin !== WEB_ORIGIN) {
      return Response.json({ error: 'Origin denied' }, { status: 403, headers: corsHeaders() });
    }

    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: corsHeaders() });
    }

    const target = new URL(incoming.pathname + incoming.search, API_ORIGIN);

    try {
      const upstreamRequest = new Request(target, request);
      const upstream = await fetch(upstreamRequest);
      const headers = new Headers(upstream.headers);
      headers.set('Cache-Control', 'no-store');
      headers.set('X-Content-Type-Options', 'nosniff');
      headers.set('Vary', 'Origin');

      console.log(JSON.stringify({
        event: 'api_proxy',
        method: request.method,
        path: incoming.pathname,
        status: upstream.status,
      }));

      return new Response(upstream.body, {
        status: upstream.status,
        statusText: upstream.statusText,
        headers,
      });
    } catch {
      console.error(JSON.stringify({
        event: 'api_proxy_failed',
        method: request.method,
        path: incoming.pathname,
      }));
      return Response.json(
        { error: 'Production API temporarily unavailable' },
        { status: 502, headers: corsHeaders() },
      );
    }
  },
};
