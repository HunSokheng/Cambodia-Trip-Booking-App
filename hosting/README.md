# Render service

## Cloudflare production API edge

The production Angular build uses the Cloudflare Worker
`cambodia-trip-booking-prod-api-edge` as its API base URL. The deployed Worker
version has not yet been updated with the customer-favorites and admin-customer
routes. The branch implementation talks directly to Supabase with the
publishable key for catalogue, authentication, booking, payment-reference, and
favorites requests; it does not use a service-role key.

The updated branch Worker forwards only `GET /v1/admin/customers` and
`POST /v1/admin/customers` to the trusted Render Node API. This routing change
is not live until the Worker is deployed. Before that deployment, configure
the non-secret Worker variable:

```text
ADMIN_API_ORIGIN=https://cambodia-trip-booking-production-api.onrender.com
```

The Worker validates this destination against an exact allowlist containing the production and staging Render API hostnames. Set the production hostname only on the production Worker and the staging hostname only on an isolated staging Worker. The Render API must separately have the protected
`SUPABASE_SERVICE_ROLE_KEY` secret configured for customer invitations.
Keep the service-role key only in the Render API environment; never copy it to
the Worker, frontend, or a repository.

The Render API's `WEB_ORIGIN` / `WEB_ORIGINS` allowlist must include the
exact production frontend origin forwarded by the Worker. The Worker itself
uses its exact `WEB_ORIGIN` value for browser CORS. Verify both allowlists
before deploying a Worker change. The staging frontend currently calls its Render API directly. A staging Worker may use `https://cambodia-trip-booking-staging-api.onrender.com` as its `ADMIN_API_ORIGIN`; do not point a staging Worker at the production API.

Run from the repository root with Node 22. The service has no third-party
runtime packages. Use a local ignored .env.render containing SUPABASE_URL and
SUPABASE_PUBLISHABLE_KEY. Set WEB_ORIGIN to the canonical HTTPS web origin used for Supabase Auth
redirects, without a trailing slash. For browser CORS, optionally set
WEB_ORIGINS to a comma-separated list of exact HTTPS origins. The API keeps
WEB_ORIGIN in the allowlist automatically. For the Angular frontends, include
`https://cambodia-trip-booking.pages.dev` and
`https://cambodia-trip-booking-staging-web.onrender.com` in WEB_ORIGINS. Native clients omit Origin.

Never expose a database password or Supabase service-role key to a browser,
mobile client, or public repository. The Admin customer invitation endpoint
uses SUPABASE_SERVICE_ROLE_KEY only inside this trusted server process, after
the caller's bearer token has been validated against the live administrator
role. Configure it as a protected Render environment secret; never put it in
the frontend environment, source code, or a committed .env file.

```sh
node --test hosting/server.test.mjs
node --env-file=.env.render hosting/start.mjs
```

GET /health/live checks the process. GET /health/ready reads the catalogue join
through Supabase with a publishable key. Both should return HTTP 200. An empty
catalogue is valid. Readiness alone cannot verify authenticated operations.

GET /v1/destinations and /v1/trips are public. POST /v1/register creates a
Supabase Auth account; POST /v1/login exchanges email and password for a session.
The Flutter app stores access and refresh tokens in encrypted device storage and
refreshes the session on startup. Authenticated routes send the access token as
Bearer; logout revokes the current Supabase session.

Use the deployment gates in [the audit](../docs/deployment-audit.md).
The Blueprint targets the Supabase branch. The separate Python backend's
Alembic migrations are incompatible with this database.

## Booking, payment, and customer administration

- `POST /v1/bookings`: creates a booking request. The database calculates the
  authoritative price and total; a request is not yet a confirmed operator
  reservation.
- `POST /v1/bookings/payment`: customer submits an ABA KHQR transaction
  reference. The booking payment becomes `pending`, never verified automatically.
- `GET /v1/admin/bookings`: Owner/Admin-only booking list, enforced by database RLS.
- `POST /v1/admin/bookings/payment`: Owner/Admin-only payment review. The admin
  must first verify the transaction in ABA Merchant App.
- `GET /v1/admin/customers`: retrieves the customer list through the
  administrator-only database RPC.
- `POST /v1/admin/customers`: invites a customer through Supabase Auth and
  completes the matching profile. The API resolves the caller's role using the
  caller's bearer token before it uses the server-only service-role key. If
  profile completion fails, it attempts to delete the newly invited Auth user
  so an incomplete account is not left behind.

See [the ABA KHQR workflow](../docs/aba-khqr-manual-payment.md) for role setup
and operational steps. The first Owner must be assigned through the Supabase SQL
Editor after the corresponding Auth account exists.


### Support and notification API

Customer endpoints:
- `GET /v1/support/tickets`
- `POST /v1/support/tickets`
- `GET /v1/notifications`
- `PATCH /v1/notifications/:id` with `{"read":true}`

Staff endpoints:
- `GET /v1/admin/support/tickets`
- `PATCH /v1/admin/support/tickets/:id` with an allowlisted status and optional reply.

RLS, not frontend guards, is the authorization boundary. The API derives ticket ownership from the verified bearer subject. Customer notification inserts are trigger-only. Cloudflare Worker rate-limit bindings are required; the Worker fails closed if the bindings or client IP are missing.


### Support and notification API

Customer endpoints:
- `GET /v1/support/tickets`
- `POST /v1/support/tickets`
- `GET /v1/notifications`
- `PATCH /v1/notifications/:id` with `{"read":true}`

Staff endpoints:
- `GET /v1/admin/support/tickets`
- `PATCH /v1/admin/support/tickets/:id` with an allowlisted status and optional reply.

RLS, not frontend guards, is the authorization boundary. The API derives ticket ownership from the verified bearer subject. Customer notification inserts are trigger-only. Cloudflare Worker rate-limit bindings are required; the Worker fails closed if the bindings or client IP are missing.


## Malware scanning with ClamAV

The Node API includes a bounded-buffer ClamAV client and isolated protocol
tests. See [the ClamAV setup and integration guide](./clamav.md) for Ubuntu
WSL installation, EICAR verification, local socket configuration, fail-closed
usage, and the production hosting boundary.

The current API does not yet provide a file-upload endpoint, so this scanner
module is not yet wired into a customer/admin upload workflow. Do not treat
uploads as scanned until a tested upload route invokes the scanner before
files are promoted to approved storage.
