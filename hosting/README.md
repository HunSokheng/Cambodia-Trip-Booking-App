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
