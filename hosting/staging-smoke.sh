#!/usr/bin/env bash
set -euo pipefail
set -x

# Exercise the current staging Worker deployment, including support/notification auth gates.

BASE_URL="${STAGING_WORKER_URL:-https://cambodia-trip-booking-staging-api-edge.hunsokheng676.workers.dev}"
WEB_ORIGIN="${STAGING_WEB_ORIGIN:-https://cambodia-trip-booking-staging-web.onrender.com}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

set +e
status="$(curl --silent --show-error --max-time 20 --output "$tmp/live.json" --write-out '%{http_code}' "$BASE_URL/health/live")"
curl_rc=$?
set -e
printf 'Worker liveness: curl_rc=%s status=%s body=' "$curl_rc" "$status"
cat "$tmp/live.json" 2>/dev/null || true
printf '\\n'
test "$curl_rc" = "0"
test "$status" = "200"
grep -q '"status":"alive"' "$tmp/live.json"

status="$(curl --silent --show-error --max-time 20 --output "$tmp/diagnostics.json" --write-out '%{http_code}' "$BASE_URL/health/diagnostics")"
test "$status" = "200"
cat "$tmp/diagnostics.json"
node -e 'const x=JSON.parse(require("node:fs").readFileSync(process.argv[1],"utf8")); if(!x.hasApiRateLimiter||!x.hasLimitFunction||!x.hasClientIp||!x.rateLimitOk||!x.supabaseConfigValid||!x.routePathPresent||x.routeProbeStatus!==200||!x.routeProbeJson) process.exit(1)' "$tmp/diagnostics.json"

status="$(curl --silent --show-error --output "$tmp/trips.json" --dump-header "$tmp/trips.headers" --write-out '%{http_code}' -H "Origin: $WEB_ORIGIN" "$BASE_URL/v1/trips")"
printf 'Trips response: status=%s body=' "$status"
cat "$tmp/trips.json"
printf '\\n'
test "$status" = "200"
grep -qiF "access-control-allow-origin: $WEB_ORIGIN" "$tmp/trips.headers"
node -e 'const fs=require("node:fs"); if(!Array.isArray(JSON.parse(fs.readFileSync(process.argv[1],"utf8")))) process.exit(1)' "$tmp/trips.json"

status="$(curl --silent --show-error --output "$tmp/unauthorized.json" --write-out '%{http_code}' "$BASE_URL/v1/bookings")"
test "$status" = "401"

status="$(curl --silent --show-error --output "$tmp/admin-unauthorized.json" --write-out '%{http_code}' "$BASE_URL/v1/admin/customers")"
test "$status" = "401"

status="$(curl --silent --show-error --output "$tmp/support-unauthorized.json" --write-out '%{http_code}' "$BASE_URL/v1/support/tickets")"
test "$status" = "401"

status="$(curl --silent --show-error --output "$tmp/notifications-unauthorized.json" --write-out '%{http_code}' "$BASE_URL/v1/notifications")"
test "$status" = "401"

status="$(curl --silent --show-error --output "$tmp/cors-denied.json" --write-out '%{http_code}' -H 'Origin: https://attacker.invalid' "$BASE_URL/v1/trips")"
test "$status" = "403"

printf '%s\n' 'Staging Worker smoke checks passed: liveness, catalogue JSON/CORS, customer auth denial, admin auth denial, and hostile-origin denial.'
