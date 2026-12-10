# Backend API (planned)

There is **no backend yet**. The app reads bundled sample data and stores
demo bookings on the device. This page describes the contract a future API
should satisfy so the `data/` layer can be swapped without UI changes.

## Configuration

| `--dart-define` | Default | Notes |
|---|---|---|
| `APP_ENV` | `dev` | `dev`, `staging` or `prod` |
| `API_BASE_URL` | `https://api.example.invalid` | must be `https://` |
| `USE_MOCK_DATA` | `true` | must be `false` in `prod` |

Use the files in `env/`: `flutter run --dart-define-from-file=env/dev.json`.
**Never put secrets in these files.** API keys belong on the server; user
tokens are obtained at sign-in and kept in secure storage (`TokenStore`).

## Client behaviour (`core/network/api_client.dart`)

- HTTPS only (requests to other schemes fail before sending).
- `Authorization: Bearer <token>` added when a token is stored.
- Logs method, path and status only, never headers or bodies.
- Errors map to `AppException`: timeouts/connection → `NetworkException`,
  401/403 → `UnauthorizedException`, 404 → `NotFoundException`,
  422/400 → `ValidationException`, other 4xx/5xx → `ServerException`.

## Suggested endpoints

| Method | Path | Maps to |
|---|---|---|
| GET | `/v1/destinations` | `DestinationRepository.fetchAll` |
| GET | `/v1/trips` | `TripRepository.fetchAll` |
| GET | `/v1/bookings` | `BookingRepository.fetchAll` |
| POST | `/v1/bookings` | `BookingRepository.create` (server re-validates price and capacity; send an `Idempotency-Key`) |
| POST | `/v1/bookings/{id}/cancel` | `BookingRepository.cancel` |

JSON shapes match the mappers in `features/*/data/` and the sample files in
`assets/mock_data/`. Payment must be handled by a certified provider's SDK;
card data must never pass through this app's code or storage.
