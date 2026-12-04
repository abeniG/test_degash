# Degash

Degash is a Flutter event discovery and ticketing application.

## Current implementation

The initial application foundation includes:

- Material 3 light and dark theme definitions.
- Feature-first event domain and data layers.
- A clearly identified in-memory demo event repository.
- Home discovery with featured events and categories.
- Event search and category filtering.
- Event detail pages with ticket quantity selection.
- Local demo booking creation and a My Tickets view.
- Profile placeholder and bottom navigation.

## Requirements

- Flutter 3.22 or newer (Dart 3.4+ recommended).
- Android Studio or Xcode for platform builds.

## Run locally

```bash
flutter pub get
flutter run
```

## Validate

```bash
flutter analyze
flutter test
```

## Backend integration status

No backend API contract, API base URL, authentication specification, or payment provider configuration was present in the initial repository. The current event repository is deliberately an in-memory demo implementation. It does not create real reservations, charge payments, issue tickets, or generate valid admission QR codes.

When backend documentation is available, implement the API client and remote data sources behind the repository boundary. Never treat a local demo booking as a paid or confirmed ticket.

## Configuration

Use a local `.env` file or a secure build-time configuration mechanism when API configuration is introduced. Do not commit credentials or payment secrets.
