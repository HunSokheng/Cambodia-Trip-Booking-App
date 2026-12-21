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
