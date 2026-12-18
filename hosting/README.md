# Render service

Run from the repository root with Node 22. The service has no third-party
runtime packages. Use a local ignored .env.render containing SUPABASE_URL and
SUPABASE_PUBLISHABLE_KEY. Set WEB_ORIGIN to the exact HTTPS Flutter web origin
without a trailing slash to enable browser access. Native clients omit Origin.
Never supply a database password or service-role key to this service.

```sh
node --test hosting/server.test.mjs
node --env-file=.env.render hosting/start.mjs
```

GET /health/live checks the process. GET /health/ready reads the catalogue join
through Supabase with a publishable key. Both should return HTTP 200. An empty
catalogue is valid. Readiness alone cannot verify authenticated operations.

GET /v1/destinations and /v1/trips are public. POST /v1/login exchanges email
and password for an access token. Send that token as Bearer for GET and POST
/v1/profile and /v1/bookings, POST /v1/bookings/cancel and POST /v1/logout.
Supabase verifies credentials and JWTs. Write routes call fixed SQL functions.
Mobile sessions require a new sign-in after restart or expiry.

Use the deployment gates in [the audit](../docs/deployment-audit.md).
The Blueprint targets the Supabase branch. The separate Python backend's
Alembic migrations are incompatible with this database.


## Booking and payment endpoints

- `POST /v1/bookings`: creates a booking request. The database calculates the
  authoritative price and total; a request is not yet a confirmed operator
  reservation.
- `POST /v1/bookings/payment`: customer submits an ABA KHQR transaction
  reference. The booking payment becomes `pending`, never verified automatically.
- `GET /v1/admin/bookings`: Owner/Admin-only booking list, enforced by database RLS.
- `POST /v1/admin/bookings/payment`: Owner/Admin-only payment review. The admin
  must first verify the transaction in ABA Merchant App.

See [the ABA KHQR workflow](../docs/aba-khqr-manual-payment.md) for role setup
and operational steps. The first Owner must be assigned through the Supabase SQL
Editor after the corresponding Auth account exists.
