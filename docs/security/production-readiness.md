# Production release and security checklist

This project currently contains sample catalogue data and demo bookings. Do not
advertise or publish it as a live booking/payment service until a real backend,
reservation workflow and payment provider have been implemented and tested.

## Android release signing

Release artifacts must be signed with a private upload/release keystore. The
Gradle build intentionally refuses to create release artifacts when signing
is not configured; it never falls back to Android's public debug key.

1. Generate a keystore locally. Run this from the repository's `android/`
   directory; `keytool` prompts for passwords instead of putting them in shell
   history:

   ```bash
   keytool -genkeypair -v -keystore upload-keystore.jks -keyalg RSA \
     -keysize 2048 -validity 10000 -alias upload
   ```

2. Copy `android/key.properties.example` to `android/key.properties`.
3. Set `storeFile`, `storePassword`, `keyAlias` and `keyPassword` to the
   values for the private keystore. Keep the keystore and properties file out
   of Git. The repository's Android ignore rules exclude both.
4. Build the release:

   ```bash
   flutter build appbundle --release \
     --dart-define-from-file=env/prod.json
   ```

Never send the keystore, passwords or signing credentials in chat, issues,
pull requests or CI logs. For CI release signing, use encrypted repository or
environment secrets and materialize the keystore only inside the runner.

## API request and token protection

The shared Dio client now permits HTTPS requests only to the configured API
origin. The bearer-token interceptor independently checks that same origin
before attaching a token, and automatic redirects are disabled so credentials
are not forwarded through an unreviewed redirect. HTTP logs contain method and
status only; URL paths, headers, query parameters and request/response bodies
are excluded because they can contain personal data.

## Android platform hardening

The release manifest explicitly allows network access for the API client, blocks
cleartext HTTP traffic, and disables Android app-data backup and device
transfer. This avoids exporting locally stored profile and booking-contact
records to cloud backup or device migration. If product requirements later
need user data migration, design an authenticated, encrypted export/import
flow rather than enabling raw app-data backup.

## Production API configuration

`env/prod.json` intentionally contains a reserved placeholder hostname until
the real production API is confirmed. Production configuration now rejects
placeholder domains (including `.invalid`, `example.com` and localhost) and
rejects mock data. Replace `API_BASE_URL` with the real HTTPS API origin only
after the backend endpoint, TLS certificate, authentication and API contract
have been verified. Do not put private API credentials in `--dart-define` or
any Flutter asset; values compiled into a mobile/web app can be extracted.

## Validation

Run locally:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
flutter test --platform chrome
flutter build web --release --dart-define-from-file=env/staging.json
flutter build apk --debug
```

The GitHub Actions workflow runs formatting, static analysis, unit/widget tests,
Chrome widget tests, a staging-configured web build, an Android debug build,
a Gitleaks secret scan, and an OSV-Scanner vulnerability scan of the Dart lockfile for changes pushed to the maintained branches and
for pull requests targeting `main`.

## Before production approval

- Confirm production API URL and health checks.
- Implement and test real authentication, reservations, cancellation,
  idempotency and payment-provider integration on the backend.
- Verify privacy notice, consent, retention and account/data deletion flows.
- Configure private release signing and protected CI secrets.
- Review dependency vulnerability alerts and resolve or document accepted risk.
- Enable branch protection/rulesets requiring CI and review before merging.
- Run Android device/emulator tests and real-browser manual acceptance tests.
- Review the final release artifact and its signing certificate.
