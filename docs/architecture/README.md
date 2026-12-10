# Architecture

Feature-first Clean Architecture with Riverpod for state and dependency
injection, and GoRouter for navigation.

```
lib/
├── main.dart                 # calls bootstrap()
├── app/                      # composition root
│   ├── bootstrap.dart        # config validation, storage, error handlers, runApp
│   ├── app.dart              # MaterialApp.router, theme, locale
│   ├── config/               # AppConfig from --dart-define
│   ├── localization/         # context.l10n, locale-aware formats, error → message
│   ├── router/               # GoRouter + StatefulShellRoute (4 tabs)
│   └── theme/                # design tokens + light/dark ThemeData
├── core/                     # framework-level, no feature knowledge
│   ├── data/                 # JsonAssetSource (bundled sample data)
│   ├── errors/               # sealed AppException hierarchy
│   ├── logging/              # AppLogger with PII redaction
│   ├── network/              # Dio client + interceptors (ready for a real API)
│   ├── providers/            # DI roots (config, stores, clock, dio)
│   ├── security/             # TokenStore (secure storage)
│   ├── storage/              # KeyValueStore: SharedPrefs / Secure / InMemory
│   ├── utils/                # formatters
│   ├── validators/           # language-neutral input validation
│   └── widgets/              # design-system components
├── shared/                   # cross-feature models, providers and widgets
├── features/<feature>/
│   ├── domain/               # entities, repository contracts, use cases (pure Dart)
│   ├── data/                 # repository implementations, JSON mappers
│   └── presentation/         # screens, widgets, Riverpod providers
└── l10n/                     # app_en.arb, app_km.arb (+ generated/)
```

## Rules

- **Dependency direction**: `presentation → domain ← data`. Domain code
  imports no Flutter and no plugin packages (only `meta`).
- **Use cases only where there is business logic**: `CreateBooking`
  (capacity, date, departure day, price and contact checks),
  `CancelBooking`, `BookingGroups`, `SearchCatalog`. Simple reads go straight
  to the repository.
- **Errors**: data sources throw `AppException` subtypes; the UI maps them to
  localized messages with `context.formats.error(e)`. Raw exception text is
  never shown or logged with personal data.
- **Storage**: personal data (profile, booking contact details) goes in
  `SecureStore` (Keychain / Android Keystore). Theme, language and
  favourites go in `SharedPrefsStore`.
- **Routing**: only ids appear in paths. The booking draft (which contains
  personal data) lives in `bookingDraftProvider`, not in the URL.

## Sample data and the future backend

`AppConfig.useMockData` (default `true`) selects the bundled JSON in
`assets/mock_data/`. Every file carries a `_notice` field, and bookings use a
`DEMO-` reference: **no payment is processed and no real reservation is
made**. `validate()` refuses to start a `prod` build with mock data.

To connect a real API, implement the repository contracts in
`features/*/data/` with `dioProvider` and swap the provider. No UI changes
are needed. See [`docs/api/README.md`](../api/README.md).
