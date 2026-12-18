# Cambodia Trip Booking deployment audit

18 December 2026 · **Release blocked** · feature/supabase-backend

No production migration, backup export, account creation, booking, deployment,
Git commit, push or remote change was performed. The checkout has one GitHub
origin. Confirm the intended Gitea repository and deployment source before
publishing. Render access is unavailable. The Blueprint proposes a free
Singapore web service with automatic deployments off.

## Database review

The prior remote preview identified project acnrjhbupbbwjjidvkee as production
and showed only the core migration. A second local migration now proposes
additional protections. The remote preview predates that file. Recheck both
hashes and pending history before seeking execution approval.

| Object | Core constraints and access | Findings and proposed changes |
| --- | --- | --- |
| profiles | UUID primary key references auth.users with cascade. Owner select, insert and update. | Limit writable columns, add contact email and home country and an invoker upsert. Contact email is independent of the login identity. |
| destinations | Text primary key, category allowlist, bounded fields and JSON arrays. Published category and province index. | Published rows readable by anonymous and authenticated clients. Remove inherited direct write and truncate grants. Validate JSON element shapes and image filenames during inventory review. |
| trips | Text primary key, restricted destination deletion, price and currency checks, weekdays, duration and group bounds. Partial published index. | Core policy exposes published children of hidden destinations. Require both publications and index all destination references. App currently accepts only integral USD prices. Empty schedules have no departures. |
| booking_requests | UUID primary key, restrictive user and trip foreign keys, indexed owner history and trip date, positive headcount, requested or cancelled, unpaid only. | Owner reads. No direct client writes. Definer functions derive user and price, check publication, date in Cambodia, weekday, group and contact input, and restrict cancellation to future owned requests. One open request per user, trip and date. This product assumption needs confirmation. No capacity reservation, operator confirmation or payment. |
| favorites | Cascading user and target foreign keys, exactly one target, partial per-user uniqueness and owner history index. | Check visibility on insert and add reverse target indexes. Owner select and delete only. The Flutter favorites feature remains device-local. |

All five tables enable RLS. The second migration replaces broad client grants
with specific grants. Owners and privileged service roles retain elevated
access. No service key belongs in Render or Flutter. Definer functions fix
the search path and qualify objects. Review function ownership, default
privileges and effective grants in a real Supabase staging project. Review
direct RPC abuse controls, email verification and account recovery before
launch. Profile updated_at currently records creation unless maintained by
the database operator. The application does not use it for conflict detection.

## Local evidence

- Docker Desktop had zero integrated distros. Backed up settings, enabled
  Ubuntu and verified the WSL socket ping and Docker Engine 29.10.2.
- Flutter 3.50.2 and Dart 3.14.2 in a temporary WSL checkout avoided Windows
  SDK paths. Analysis clean. All 55 tests passed, including four simulated
  live API tests. Flutter resolved 11 dependency changes in that copy.
  Reconcile the toolchain and lockfile before producing a release.
- Final release-mode web and Android APK builds passed in the disposable
  checkout with env/prod.json. The APK was 61.3 MB and debug-signed.
  Android emitted a Cupertino icon font warning and a Gradle file-watcher
  warning. Rebuilding with dependency resolution enabled corrected an initial
  integration_test plugin registration failure. No iOS build was attempted.
- Both Node HTTP tests passed with simulated upstream responses. There are
  no npm runtime dependencies. The Dart advisory scan flagged zero of 114
  reported packages. This does not cover native dependencies or runtime CVEs.
- Gitleaks 8.30.1 found one local preference constant, favourites.v1.
  After a line-specific false-positive annotation the Git-visible file scan
  passed. No history scan. The ignored .env.render has only the project URL
  and publishable key. Keep private credentials and exports outside OneDrive.
- Run bash scripts/qa/postgres.sh from the root for the network-isolated
  PostgreSQL 17 migration and privilege checks. These passed. The PGlite
  0.6.3 test in scripts/qa/rls.mjs also passed, including hidden trips,
  cross-user isolation, denied direct writes, price and group checks, retry
  and cancellation. Run it from the repository root with PGlite installed
  beside the script in a temporary directory. Both fixtures simulate auth.uid.
  Neither exercises hosted Auth, real JWT verification or PostgREST.
- A previous local API probe against production saw HTTP 200 on liveness
  and 503 on readiness with upstream 404. No public Render endpoint exists
  in this checkout. The current code has no live end-to-end verification.

## Release gates and recovery

1. Review both SQL files and rehearse on an isolated Supabase staging project.
   Exercise two real test accounts, cross-account denial, duplicate submissions,
   stale prices, revoked sessions, hidden inventory and cancellation. Verify
   privileged roles, default grants and Auth settings independently of local
   config. Keep synthetic data out of production.
2. Before any production action, obtain approval for a backup window and
   confirm backup or PITR availability and retention. Record UTC recovery
   point, project reference, migration history, schema, row counts and grants.
   If required, use an approved encrypted logical export of schema, roles and
   data to restricted storage. Back up Storage objects and configuration
   separately. Verify checksums and restore into a separate protected project.
   Verify identity mappings, row counts, RLS and application reads there.
   No production backup or restore rehearsal has been verified yet.
3. Preview the exact linked production migration set with Supabase CLI 3.6
   using supabase db push --remote --dry-run. Stop on drift. Require explicit
   approval naming both files and the target before applying. Keep client
   access gated during rollout. The core schema alone has weaker grants.
4. After staging validation, repository confirmation and deployment approval,
   deploy a reviewed revision through Render. Configure the publishable key
   and exact WEB_ORIGIN for web clients. Verify rate limiting at the ingress,
   auth throttling, log redaction, TLS, monitoring and alerting. Check both
   health endpoints and public catalogue as well as missing and expired JWTs.
5. Replace the .invalid production API placeholder only with the verified HTTPS
   origin. Rebuild Flutter. Production mode blocks login on the placeholder.
   Auth supports existing accounts with manual re-login on expiry. Review new
   English strings for Khmer localization. Use a real release signing key for
   Android. Obtain separate approval for any production smoke-test writes.
   Verify profile persistence, booking request, status and cancellation with
   authorized test identities and confirm the other identity sees no records.
6. On failure, stop writes, disable the release and return to the last verified
   app version. Keep tables and migration history intact. If the core migration
   alone succeeds, restrict API access until grants are fixed. Prefer a reviewed
   corrective migration. For data loss, preserve the failed state, recover to
   a separate instance, reconcile intervening writes, verify and seek explicit
   approval before any restore or cutover. Never reset the hosted database.

See [Supabase backups](https://supabase.com/docs/guides/platform/backups),
[Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security)
and the [Render Blueprint reference](https://render.com/docs/blueprint-spec).
