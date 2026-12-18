# Supabase local development

This project uses the Supabase CLI and Docker for free local development.
The local stack is separate from the hosted Supabase project.

## Safety rules

- Work on `feature/supabase-backend`; do not merge to `main` as part of setup.
- Do not run `supabase link`, `supabase db push`, `supabase db reset --linked`,
  or any remote deployment command during local development.
- Do not add database passwords, access tokens, publishable keys, secret keys,
  or service-role keys to Git.
- Never put a Supabase secret/service-role key in the Flutter app.
- The local Supabase stack is for development only. Do not expose it to the
  public internet.
- The local seed is intentionally empty. The bundled JSON catalogue contains
  fictional sample trips, hosts, prices, schedules and ratings; do not publish
  these as real listings.

## Prerequisites

- Docker Desktop (Windows) or Docker Engine (Linux/WSL2), running.
- Supabase CLI installed and available as `supabase`.
- Git and Flutter/Dart for the mobile application.

Verify the tools:

```bash
docker --version
docker info
supabase --version
supabase --help
supabase migration --help
```

## Start the local stack

From the repository root:

```bash
supabase start
```

The CLI prints local API, database, Studio and development credentials.
Open the local Studio URL printed by the command (normally
`http://127.0.0.1:54323`).

Apply/rebuild the local schema from the checked-in migration:

```bash
supabase db reset
supabase migration list --local
```

`supabase db reset` without `--linked` targets the local database. Never add
`--linked` in this development workflow.

## Stop the local stack

```bash
supabase stop
```

## Schema overview

| Table | Purpose | Client access |
|---|---|---|
| `profiles` | Private user profile | Owner only |
| `destinations` | Destination catalogue | Published rows are public |
| `trips` | Trip and local-host catalogue | Published rows are public |
| `booking_requests` | Reservation requests | Owner can read; writes reserved for Edge Functions |
| `favorites` | Saved destinations or trips | Owner only |

All application tables have Row Level Security enabled. New catalogue rows
default to unpublished/draft. Booking requests default to `requested` and
`unpaid`; there is no payment processing in this stage.

## Add future migrations

Create each migration using the Supabase CLI (do not invent timestamps):

```bash
supabase migration new descriptive_change_name
```

Edit the generated SQL file, then verify it locally:

```bash
supabase db reset
supabase migration list --local
```

Review SQL and RLS policies before committing. Do not deploy to the hosted
project until a separate deployment step has been explicitly approved.

## Current limitations

This stage only establishes the local database foundation. It does not yet
connect Flutter repositories, implement Auth screens, create Edge Functions,
or deploy migrations to the hosted Supabase project.
