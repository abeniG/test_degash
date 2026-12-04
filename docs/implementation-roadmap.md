# Degash local-first implementation

## Implemented
- Flutter / Riverpod application foundation
- Material 3 light and dark themes
- SQLite schema for users, events, bookings, and preferences
- Seeded Addis Ababa sample events
- Local registration and login with bcrypt password hashing
- Secure-storage session identifier and session restoration
- Persistent local bookings and QR reference screen
- Event discovery, text/category/price filters, and sorting
- Profile editing, local password change, notification preference, privacy information, and logout
- GitHub Actions workflow for Flutter analysis and tests

## Local-only limitations
- No cloud sync, cross-device accounts, server password recovery, email verification, SMS OTP, push notification delivery, real payments, inventory locking, or venue QR validation.
- Demo ticket QR values are local booking references only, not admission credentials.
- Event image URLs need internet; fallback artwork is shown if images cannot load.
- Clearing app data or uninstalling can remove local accounts and bookings.

## Validation
Run flutter pub get, flutter analyze, and flutter test using Flutter stable and Dart 3.6 or newer.
