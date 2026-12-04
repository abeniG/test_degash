# Degash

Degash is an offline-first Flutter event discovery and local ticket reservation application.

## Features
- Local registration and sign-in with bcrypt password hashing.
- Secure local session identifier storage.
- SQLite database for accounts, events, bookings, and preferences.
- Seeded sample events in Addis Ababa.
- Featured event discovery and event detail pages.
- Search by event name, category, venue, or city.
- Category, price filtering, and sorting.
- Local demo ticket reservations with quantity selection.
- Locally generated QR references for demo bookings.
- Booking history, profile editing, password changes, and sign out.
- Material 3 light and dark themes.

## Requirements
- Flutter stable with Dart 3.6 or newer.
- Android Studio or Xcode for device builds.

## Run
~~~sh
flutter pub get
flutter run
~~~

## Validate
~~~sh
flutter analyze
flutter test
~~~

## Local-only operation and limitations
Degash does not require a backend. User accounts, preferences, seeded event records, and reservations are stored in the app's SQLite database on the current device. A secure-storage entry remembers the signed-in local user.

There is no cloud account, cross-device sync, email verification, SMS OTP, server password recovery, real payment processing, inventory locking, push notification delivery, or venue-side ticket validation. The QR code is a locally generated booking reference for demonstration and is not a valid admission credential. The event images currently use remote image URLs and display fallback artwork when unavailable; the app's core database and booking flows remain local.

Local credentials and records are device-specific. Clearing app storage or uninstalling the app may remove them. Do not use this local-only implementation to store real payment details or represent demo reservations as paid tickets.

## Architecture
~~~text
lib/
  core/
    database/
    theme/
  features/
    authentication/
      data/
      presentation/
    booking/
      data/
      presentation/
    events/
      data/
      domain/
      presentation/
~~~

Riverpod manages presentation state. Repositories isolate SQLite access from the UI. The database is initialized before the app starts and seeds sample events on first creation.
