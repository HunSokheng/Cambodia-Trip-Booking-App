# Team conventions

## Branches

`main` is always releasable and protected: changes land only through pull
requests with green CI.

Branch names use `type/short-kebab-description`:

| Type | Use for | Example |
|---|---|---|
| `feat/` | New user-facing feature | `feat/khmer-search` |
| `fix/` | Bug fix | `fix/booking-date-timezone` |
| `refactor/` | Code change without behaviour change | `refactor/catalog-use-cases` |
| `test/` | Tests only | `test/booking-flow-integration` |
| `docs/` | Documentation only | `docs/api-contract` |
| `chore/` | Tooling, dependencies, CI | `chore/bump-go-router` |

## Commits

Follow [Conventional Commits](https://www.conventionalcommits.org):

```
<type>(<scope>): <imperative summary, max 72 chars>

<optional body: what and why, wrapped at 72>

<optional footer: Closes #123, BREAKING CHANGE: ...>
```

Types are the same as for branches, and the scope is a feature folder, e.g.
`feat(bookings): allow cancelling upcoming trips` or
`fix(l10n): correct Khmer date format`.

## Pull requests

1. Branch from the latest `main`.
2. Keep PRs small and focused, ideally under about 400 changed lines.
3. Run `bash scripts/verify.sh` locally before pushing.
4. Fill in the PR template, including screenshots for UI changes.
5. You need at least one approving review and passing CI.
6. Use **squash merge**, with the PR title as the commit message.

## Code style

- `dart format` (CI enforces it) and `flutter analyze --fatal-infos` with zero
  issues.
- Use `package:cambodia_trip_booking/...` imports, never relative imports
  across features.
- A feature may import from `core/`, `shared/` and its own folder. It must
  **not** import another feature's `data/` or `presentation/` internals. Go
  through that feature's `domain/` or a provider instead.
- No hard-coded user-facing strings: add them to `lib/l10n/app_en.arb` and
  `lib/l10n/app_km.arb`.
- No hard-coded colours or spacing: use `AppColors`, `AppSpacing`,
  `AppRadius` and `Theme.of(context)`.
- Keep widgets small. Split once a `build` method passes about 80 lines or
  nests too deeply.
- Never log personal data (names, emails, phones) or secrets. Use
  `AppLogger`, which redacts known sensitive keys.

## Tests

- Domain logic and use cases: unit tests in `test/features/<feature>/domain`.
- Repositories: unit tests with `InMemoryStore`.
- Reusable widgets: widget tests in `test/core` or `test/shared`.
- Critical user journeys: `integration_test/` on an emulator or device.
