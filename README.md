# Cambodia Trip Booking App

A Flutter mobile app (Android & iOS) for discovering Cambodian destinations,
exploring locally hosted experiences and planning trips. It was built as a
UI/UX project at the **Royal University of Phnom Penh**, following the
**TripLocal** concept: every trip is led by a local host.

> **Prototype notice.** Destinations describe real places, but every trip,
> price, schedule, host and rating is **sample data**. Bookings are **demo
> bookings** saved only on the device, with a `DEMO-` reference. No payment
> is processed and no reservation is made with any operator. The app states
> this on the trip, review, confirmation and booking screens.

---

## Features

| Area | What you can do |
|---|---|
| **Home** | TripLocal header, Cambodia discovery title, search bar, category shortcuts, horizontal popular-destination rail, top experiences, "Travel with locals" highlight, pull-to-refresh |
| **Explore** | Search by name, Khmer name, province or keyword; switch between *Destinations* and *Trips*; filter by category (Temples, Beaches, Nature, City, Culture); responsive grid; empty state with "Clear filters" |
| **Destination details** | Hero photo, Khmer name, rating, description, travel information (best time, suggested stay, getting there, entry), highlights, local tips, trips available there, save to favourites |
| **Trip details** | Price, duration, departure days/time/point, group size, languages, local host profile, itinerary timeline, what's included and not included |
| **Booking** | 3-step demo flow. **Step 1:** pick a departure date (only the trip's departure days can be chosen), set travellers (1 to the group maximum), enter validated contact details, add special requests. **Step 2:** review details and price breakdown, acknowledge the demo. **Step 3:** select a demo payment method and confirm. No payment is processed; the local confirmation includes a reference |
| **My Bookings** | Upcoming / Past / Cancelled tabs with counts, booking details, cancel with confirmation, empty states |
| **Profile** | Edit personal details (used to pre-fill bookings), stats, next trip, saved destinations, light/dark/system theme, about & photo credits, reset app data |

Plus: loading, empty and error states (with retry) throughout, light and
dark themes, data that survives app restarts, and screen-reader labels on
cards, ratings and steppers.

---

## Tech stack

- **Flutter 3.44+ / Dart 3.12+** (stable; see the environment guide for the
  installed Windows and WSL toolchains).
- **Material 3** with shared color, typography, spacing and radius tokens.
- **Riverpod** for state and dependency injection; **GoRouter** for navigation.
- **Dio** with HTTPS-only configuration for future API integration; the current
  prototype makes no network requests.
- **Flutter Secure Storage** for personal booking/profile data and
  **Shared Preferences** for non-sensitive settings and favourites.
- English and Khmer localization using generated ARB support.

## Project structure

```
lib/
├── main.dart
├── app/                          # Bootstrap, configuration, router, theme
├── core/                         # Errors, logging, network, security, storage
├── features/
│   ├── booking_flow/
│   ├── bookings/
│   ├── destinations/
│   ├── explore/
│   ├── favorites/
│   ├── home/
│   ├── profile/
│   ├── settings/
│   ├── shell/
│   └── trips/                    # Features separate data/domain/presentation
├── l10n/                         # English/Khmer ARB and generated localizations
└── shared/                       # Cross-feature models, providers and widgets
test/
├── core/
├── features/
└── widget_test.dart
docs/
├── architecture/
├── development/
└── setup/
```

**Layers.** Presentation depends on domain contracts; data implements those
contracts. Providers wire implementations into the UI. See
[`docs/architecture/README.md`](docs/architecture/README.md).

---

## Getting started

### 1. Prerequisites

- Flutter 3.44+ and Dart 3.12+.
- For Android development on this Windows machine, use the configured Ubuntu
  WSL2 toolchain described in [`docs/setup/environment.md`](docs/setup/environment.md).
- For iOS: a Mac with Xcode.

The native platform folders are already in the repository; do not run
`flutter create` over this project. Use either Windows or WSL for a checkout at
a time because both environments share generated `.dart_tool` and `build`
files.

### 2. Install dependencies and run

In the Ubuntu WSL terminal:
```bash
cd /mnt/c/Users/Sokheng/OneDrive/Desktop/CambodiaTrip-BookingApp/Cambodia-Trip-Booking-App
flutter pub get
bash scripts/verify.sh
flutter devices
flutter run -d linux --dart-define-from-file=env/dev.json
```

After an Android emulator or device is configured, run with its device id:
`flutter run -d <device-id> --dart-define-from-file=env/dev.json`.
`flutter run -d chrome` is for a terminal where Chrome is installed and
discoverable; WSL does not automatically detect Windows Chrome.

Build a debug APK with `flutter build apk --debug`; the output is in
`build/app/outputs/flutter-apk/`.

---

## Testing & verification

```bash
bash scripts/verify.sh                   # localization, formatting, analysis, tests
bash scripts/verify.sh --build           # + debug APK
```

What the tests cover:

- **Core:** app configuration, logging/redaction, errors, networking, secure
  storage and validation.
- **Features:** catalog data, search, booking validation and persistence,
  favourites, settings and provider state.
- **Widget:** app launch and the booking flow.

CI: `.github/workflows/flutter_ci.yml` runs formatting, analysis and tests on
every push and pull request to `main`.

### Manual checklist (emulator or device)

1. **Home** loads with a short spinner, then shows the popular-destination
   rail. Swipe it, tap a card, and the photo animates into the details screen.
2. Search "beach" on Home. It opens **Explore** with results. Try the category
   chips and the Destinations/Trips toggle. Search "zzz" to see the empty state.
3. Open a trip and choose **Book now**. Tap **Review booking** with empty
   fields and check the error messages. Then fill in valid details, review,
   acknowledge the demo, select a demo payment method, and confirm.
4. **My Bookings** shows the booking under *Upcoming*. Open it, cancel it, and
   check that it moves to *Cancelled*.
5. **Profile:** edit details, switch Light/Dark, open *About & photo credits*,
   and try *Reset app data*.
6. Close and reopen the app. Bookings, favourites, profile and theme should
   still be there.
7. **Screen sizes:** try a small phone (e.g. 360×640), a large phone and a
   tablet emulator. Also set system font size to the largest setting and
   confirm that text wraps instead of clipping.

---

## Connecting a real backend later

1. Implement `CatalogRepository` (e.g. `ApiCatalogRepository` using REST)
   and `BookingRepository` (POST bookings and return the server's reference).
2. Wire the implementations through the existing Riverpod providers.
3. Add authentication, and store tokens with platform secure storage, not
   `shared_preferences`.
4. Use a certified payment provider. The app has no payment code.

The UI needs no changes, because screens depend only on the controllers and
interfaces.

## Security & privacy notes

- Only non-secret data is stored locally: demo bookings, profile name, email
  and phone, favourites and theme. The edit-profile screen tells users not to
  enter passwords or card numbers.
- All inputs are validated and length-limited. Stored data is parsed
  defensively, so corrupt data resets instead of crashing.
- The app makes no network requests and has no analytics or tracking.
- *Reset app data* in Profile removes everything stored on the device.

## Known limitations

- Trips, prices, hosts, ratings and schedules are sample data. Entry fees and
  travel times are approximate.
- No user accounts, real reservations, payments or notifications.
- English and Khmer UI translations are provided; additional languages can be
  added with ARB files.
- Destination photos: one per destination (no galleries yet).

## Credits

Destination photos are from Wikimedia Commons under Creative Commons
licences. Full attribution is in [CREDITS.md](CREDITS.md) and inside the app.
