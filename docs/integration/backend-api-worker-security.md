# Focused Backend Integration Branch

Branch: `integration/backend-api-worker-security`  
Base: `main` at `9de909b0a99e4dab5ce038d4a6d122aee4d68a3c`

## Scope

This branch contains only the backend API/Cloudflare Worker integration, its Node regression tests, Supabase configuration/migrations and SQL security tests, and the CI workflows needed to validate those files. It deliberately excludes Flutter UI/product feature changes from `feature/supabase-backend`.

No Render Blueprint or deployment action is included. No production secret, production database, or production Worker was changed.

## Migration-history reconciliation

The connected staging database reports these ten applied migration versions. The branch now stores the corresponding SQL files using those exact version identifiers:

| Remote version | Canonical migration file |
|---|---|
| `20261219033753` | `20261219033753_create_trip_booking_core.sql` |
| `20261219033758` | `20261219033758_harden_access.sql` |
| `20261219033803` | `20261219033803_admin_aba_khqr_payments.sql` |
| `20261219033805` | `20261219033805_current_user_role.sql` |
| `20261219173926` | `20261219173926_approve_product_role_identifiers.sql` |
| `20261220093801` | `20261220093801_auth_profile_bootstrap_and_admin_customer_rpc.sql` |
| `20261220094438` | `20261220094438_admin_customer_rpc_invoker.sql` |
| `20261220142143` | `20261220142143_add_missing_fk_indexes_user_roles_and_booking_verifier.sql` |
| `20261221170921` | `20261221170921_restrict_payment_review_columns.sql` |
| `20261221171019` | `20261221171019_isolate_admin_payment_review_privilege.sql` |
| `20261221175850` | `20261221175850_customer_support_notifications.sql` |
| `20261221180726` | `20261221180726_restrict_support_notification_grants.sql` |
| `20261221180726` | `20261221180726_restrict_support_notification_grants.sql` |

The older local file `20261220000100_restrict_payment_review_columns.sql` was excluded because its content is byte-identical to the applied `20261221170921` migration and that older version is not in the remote migration list. This avoids running the same DDL twice on a fresh local database.

**Important verification boundary:** the Supabase migration-list API exposes version/name metadata, not the original SQL text stored when each migration was applied. The mapping above reconciles identifiers and names, but it does not prove byte-for-byte equivalence with the historical remote SQL. Before any remote migration repair or push, compare the resulting schema and function definitions against staging and obtain explicit approval. No `migration repair`, `db push`, or remote DDL was executed.

## Worker origin isolation

The Worker accepts only these fixed Render API hostnames for the server-side admin proxy:

- Production: `cambodia-trip-booking-production-api.onrender.com`
- Staging: `cambodia-trip-booking-staging-api.onrender.com`

Set the matching `ADMIN_API_ORIGIN` on each environment. Never configure a staging Worker to call production. Arbitrary hosts, credentials, ports, paths, query strings and fragments remain rejected.

## Staging data and test accounts

The repository seed remains intentionally empty. Fictional prototype listings must not be published as real inventory. The connected staging project currently has no published trips, and the available integration does not provide an authorized Auth-user invitation/password-creation action. Therefore no customer/operator/super-admin accounts or booking rows were fabricated. Add deterministic fixtures only through a reviewed staging-only seed or authorized test-account provisioning workflow.

## Validation

The branch CI is configured to run Node API/Worker tests, Gitleaks/Semgrep security scans, local Supabase migrations and pgTAP assertions on pull requests targeting `main`. These workflows must pass on this branch before a backend PR is considered ready.

The branch is prepared for review only. It has not been merged, deployed, or applied to a hosted database.


## Customer support and notifications

Added and applied staging migration `20261221175850_customer_support_notifications`:

- `support_tickets`: customers can create and read only their own tickets; owner/admin/operator/super-admin staff can read the queue and update status/reply. Customer identity is derived from the verified bearer subject, never accepted from the request body.
- `notifications`: customers can read and mark their own notifications; direct client inserts are denied.
- Booking creation/cancellation and payment status changes create customer notifications. A support staff reply creates a customer notification.
- The Node API and Worker expose customer support/notification routes and an admin support queue. Worker routing is still guarded by Supabase RLS.

A rollback-only transaction on staging passed these assertions: booking request created through `request_trip`; future booking cancelled through `cancel_trip_request`; customer could not update their ticket status; staff could update and reply; booking/cancellation/support-reply notifications were created; owner could mark their notifications read; a second customer could not read the first customer's ticket or notifications. The transaction was rolled back.

After rollback, persistent staging counts are: one QA destination, one QA trip, zero bookings, zero support tickets and zero notifications.

## Staging Worker deployment

The staging Worker is deployed at:

`https://cambodia-trip-booking-staging-api-edge.hunsokheng676.workers.dev`

Latest deployment id: `836a35e7-12ee-4e2e-82af-eef14e58166a`  
Latest version id: `dc667cbf-f114-4966-8bd3-6c98ff8975f6` (100% on workers.dev).

It uses the staging Supabase project and staging Render API origin only. Cloudflare reports observability enabled and the two rate-limit bindings configured. The Worker enforces 10 auth-sensitive requests/minute and 120 general API requests/minute per Cloudflare location. These bindings are deployed on staging only; production Worker configuration has not been changed.

The live HTTP smoke script is committed at `hosting/staging-smoke.sh` and is part of the draft PR's API CI. Latest API CI passed the smoke against the final staging Worker deployment.

## Current review state

- Focused backend draft PR: https://github.com/HunSokheng/Cambodia-Trip-Booking-App/pull/21
- Branch: `integration/backend-api-worker-security`
- No unrelated Flutter changes are included.
- No Render service deployment, production Worker deployment, or production database change occurred.


## Grant correction — 2026-12-21

The first local Supabase CI run exposed inherited table-level grants on the new support/notification tables. A corrective migration `20261221180726_restrict_support_notification_grants` was applied to staging and committed to this branch. It revokes inherited table grants, then grants only the required support-ticket SELECT/INSERT and staff-update columns, plus notification SELECT and read_at update. Staging catalog checks now confirm no authenticated DELETE on tickets, no authenticated INSERT on notifications, and no customer update privileges on ticket owner/message fields. The next CI run must confirm all 14 pgTAP assertions pass on a clean local database.


## Grant correction — 2026-12-21

The first local Supabase CI run exposed inherited table-level grants on the new support/notification tables. A corrective migration `20261221180726_restrict_support_notification_grants` was applied to staging and committed to this branch. It revokes inherited table grants, then grants only the required support-ticket SELECT/INSERT and staff-update columns, plus notification SELECT and read_at update. Staging catalog checks now confirm no authenticated DELETE on tickets, no authenticated INSERT on notifications, and no customer update privileges on ticket owner/message fields. The next CI run must confirm all 14 pgTAP assertions pass on a clean local database.


The staging Worker was redeployed after support/notification routes and redirect handling were corrected. Cloudflare confirms the final version is active at 100% on workers.dev with observability and both rate-limit bindings. API CI passed against this final deployment. Temporary staging diagnostics were removed before the final deployment.


## Final backend CI evidence — 2026-12-22

API CI passed on head `db9fa7357bf17ed08a79edbdf9affa31bc5e5904`: 22 Node API tests and 16 Worker tests passed. The staging HTTP smoke passed liveness, public trip JSON and CORS, unauthorized customer/admin/support/notification routes, and hostile-origin denial. Backend Security Scans passed. Supabase Local Database CI passed on the same head: 47 pgTAP assertions across two SQL test files passed on a clean local database.


Final release-gate snapshot: API CI, Backend Security Scans, and Supabase Local Database CI all passed on commit `db9fa7357bf17ed08a79edbdf9affa31bc5e5904`. The staging Worker final deployment is 100% active at workers.dev; deployment `c4f9cb84-7557-4925-bdf6-d1872b3963d6`, version `fa053a2b-049a-40df-8580-6c336523ad46`. The smoke suite passed after temporary diagnostics were removed.
