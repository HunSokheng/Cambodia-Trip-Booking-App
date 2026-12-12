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

- **Flutter 3.44 / Dart 3.12** (stable). Works with Dart ≥ 3.8.
- **Material 3**, theme generated from one seed colour.
- State: Flutter's own `ChangeNotifier` + `ListenableBuilder`, no state
  management package.
- One runtime plugin: **`shared_preferences`**, for local data.
- No code generation and no network calls. All photos are bundled.

## Project structure

```
lib/
├── main.dart                     # Entry point: storage + dependencies
├── app/
│   ├── app.dart                  # MaterialApp, light/dark themes
│   ├── app_scope.dart            # Dependency wiring (swap mock -> API here)
│   ├── app_navigation.dart       # Bottom-tab state, Home -> Explore intents
│   └── routes.dart               # All screen-to-screen navigation
├── core/                         # App-agnostic building blocks
│   ├── theme/app_theme.dart      # Colours, spacing, radii, component themes
│   ├── storage/                  # KeyValueStore interface + implementations
│   ├── utils/                    # Formatters, form validators
│   └── widgets/                  # Image, state views, shared UI pieces
├── data/                         # Pure Dart (no Flutter imports)
│   ├── models/                   # Destination, Trip, Booking, UserProfile
│   ├── mock/mock_catalog.dart    # ⚠ Clearly labelled SAMPLE data
│   ├── repositories/             # Interfaces + mock/local implementations
│   └── photo_credits.dart
├── state/                        # ChangeNotifier controllers
│   ├── catalog_controller.dart   # Destinations & trips, search, cache
│   ├── bookings_controller.dart  # Demo bookings
│   └── profile_controller.dart   # Profile, favourites, theme
└── features/                     # Screens, grouped by feature
    ├── shell/  home/  explore/  trips/  booking/  bookings/  profile/
    └── shared/                   # Domain widgets: cards, favourite button…
test/
├── unit/                         # Formatters, validators, models, repositories, controllers
├── features/booking_flow_test.dart   # Booking form -> review -> confirmation
└── widget_test.dart              # App launch, tab navigation, error/retry, dark mode
assets/images/destinations/       # 10 licensed photos (see CREDITS.md)
```

**Layers.** UI → controllers → repository *interfaces* → implementations.
Screens never touch storage or mock data directly.

---

## Getting started

### 1. Prerequisites

- Flutter SDK (stable, 3.32 or newer). Check with `flutter --version`.
- For Android: Android Studio with an emulator, or a device with USB debugging.
- For iOS: a Mac with Xcode.
- Run `flutter doctor` and resolve any issues.

### 2. Generate the Android/iOS platform folders (first time only)

This repository contains the app source, assets and tests. Generate the
native shells once with `flutter create`. It **does not overwrite existing
files** such as `lib/`, `pubspec.yaml`, `README.md` or `test/widget_test.dart`.

```bash
flutter create . --project-name cambodia_trip_booking --org com.rupp.cambodiatrip --platforms=android,ios
```

Optional: change the name shown under the app icon to "Cambodia Trip":

- Android: `android/app/src/main/AndroidManifest.xml` → `android:label="Cambodia Trip"`
- iOS: `ios/Runner/Info.plist` → `CFBundleDisplayName` = `Cambodia Trip`

### 3. Install dependencies and run

```bash
flutter pub get
flutter devices          # list emulators/devices
flutter run              # or: flutter run -d <device-id>
```

Build a release APK with `flutter build apk --release`. The output is in
`build/app/outputs/flutter-apk/`.

---

## Testing & verification

```bash
flutter analyze                          # static analysis (strict lints)
dart format --set-exit-if-changed lib test
flutter test                             # all unit + widget tests
flutter test test/unit                   # unit tests only
```

What the tests cover:

- **Unit:** currency/date formatting, input validation, departure-date
  generation (including month and year boundaries), price calculation,
  booking JSON round-trip, upcoming/past/cancelled classification, mock-data
  integrity, booking persistence/cancel/corrupt-data handling, catalogue
  search and error recovery, favourites and theme persistence.
- **Widget:** app launch, all four tabs, error state with **Try again**, dark
  mode switch, booking validation messages, traveller limits and live total,
  and a full booking from form to confirmation.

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
2. Pass them into `AppDependencies.create(...)` in `lib/main.dart`.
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
- English UI only; Khmer appears in destination names and greetings. Full
  Khmer localisation is a natural next step (`flutter_localizations` + ARB files).
- Destination photos: one per destination (no galleries yet).

## Credits

Destination photos are from Wikimedia Commons under Creative Commons
licences. Full attribution is in [CREDITS.md](CREDITS.md) and inside the app.
