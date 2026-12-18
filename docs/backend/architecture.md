# Backend architecture and launch status

## Current implementation

The first backend slice is a Python 3.12 FastAPI service backed by PostgreSQL.
SQLAlchemy models and an Alembic initial migration define users, destinations,
trips and booking requests. Passwords are hashed with Argon2. Login issues
short-lived signed JWT access tokens. Protected endpoints verify the token and
load the active account from the database.

Public catalogue endpoints return only records explicitly marked as published.
No sample/demo records are seeded or published by the migration. Booking
requests are created with status `requested` and payment status `unpaid`.
They are not confirmed reservations and no payment is taken. An
`Idempotency-Key` header prevents repeat booking submissions for a given user.

## Initial API

- `GET /health/live`: process liveness.
- `GET /health/ready`: database readiness.
- `POST /v1/auth/register`, `POST /v1/auth/login`, `GET /v1/me`.
- `GET /v1/destinations`, `GET /v1/trips`.
- `POST /v1/bookings`, `GET /v1/bookings`,
  `POST /v1/bookings/{id}/cancel`.

Interactive API documentation is available at `/docs` in non-production
environments; FastAPI's schema endpoints remain enabled in this initial slice.

## Before accepting real customers

This is a backend foundation, not a completed commercial booking platform.
Before production customer traffic, implement and independently test:
email verification and password reset; login/registration rate limits and
abuse controls; refresh-token rotation and revocation; admin authentication
and audited catalogue management; supplier inventory/availability and
operator confirmation; booking state transitions and cancellation policy;
transaction-safe idempotency under concurrent requests; payment-provider
checkout and signed webhook verification; notification delivery; privacy
notice, consent, retention and account deletion; structured audit logs,
monitoring, alerting, backup/restore drills and incident response.

The app must not claim that a request is confirmed or paid until a verified
operator and payment integration support those states. Do not add fictional
inventory or prices to the production catalogue.
