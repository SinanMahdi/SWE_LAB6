# HealthFinder Flutter app

The mobile and web client of HealthFinder v2. See the [project README](../README.md)
for setup, architecture and tests.

```powershell
flutter pub get
flutter test --coverage
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Layout: `lib/core` (API client, session, dependency injection, validators),
`lib/models`, `lib/repositories` (one per backend module), `lib/screens`,
`lib/widgets`. Tests mirror this layout under `test/`.
