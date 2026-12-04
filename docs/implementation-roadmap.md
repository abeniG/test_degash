# Degash implementation roadmap

## Foundation — committed
- Flutter package metadata and analyzer configuration
- Material 3 light/dark themes
- Feature-first event domain and repository boundary
- Demo discovery, search/category filtering, event detail, and local demo booking flow
- My Tickets and profile starter screens
- Initial widget test and GitHub Actions CI workflow

## Next implementation phases
1. Obtain and document backend API contracts, authentication/session rules, and environment configuration.
2. Implement registration, login, OTP, password reset, secure token storage, and logout.
3. Replace demo event data with remote API data sources and repository implementations.
4. Add server-backed event search, date/location/price filters, and pagination.
5. Implement booking lifecycle and payment gateway using the provider's documented contract.
6. Add issued ticket retrieval and QR rendering only for server-issued ticket payloads.
7. Complete profile editing, notification preferences, privacy, and support.
8. Add integration tests, accessibility checks, performance review, and release configuration.

## Acceptance and safety
- Never mark a demo booking as paid or confirmed.
- Never fabricate API endpoints, payment outcomes, ticket IDs, or QR payloads.
- Keep credentials out of source control.
- Run flutter analyze and flutter test after each implementation phase.
- CI currently runs analyze and tests on pushes and pull requests to main.
