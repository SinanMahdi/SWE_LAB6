# HealthFinder v2

Find a doctor or hospital anywhere in Bangladesh, take a serial in the doctor's
chamber, pay the consultation fee and get notified, from one Flutter app.

HealthFinder v1 was a static Flutter directory: 69 doctors and 64 hospitals
were hard-coded in Dart lists, and "Book an Appointment" only opened the phone
dialer. v2 (CSE 3206 Software Engineering Sessional project) adds a PHP + MySQL
backend and four new modules, built with an incremental process, TDD, design
patterns, CI and a pull-request workflow.

![App tour (screenshots taken by the Selenium suite)](docs/screenshots/app_tour.png)

## Modules

| # | Module | What it does |
|---|--------|--------------|
| 1 | Accounts | Register and log in with a Bangladeshi mobile number; hashed passwords, 7-day bearer tokens, guest mode |
| 2 | Doctor directory | Search by division, district, speciality and name; details with weekly chamber schedule and fee |
| 3 | Hospital directory | Search hospitals by location and name |
| 4 | Appointments | Take a serial on an open chamber day (capacity, 30-day window, one per patient/doctor/day), reporting time, cancel |
| 5 | Payments | Fee quote (standard, or half for a follow-up within 30 days), pay with bKash, card or cash at the chamber (sandbox) |
| 6 | Notifications | In-app inbox and SMS for booking, cancellation and payment |

## Architecture

![Components and deployment](docs/uml/deployment.png)

| Layer | Technology |
|-------|------------|
| App | Flutter 3.47 (Android and web), `http`, `shared_preferences` |
| API | PHP 8.2, no framework: router, kernel, modules (PSR-4, Composer) |
| Database | MySQL / MariaDB (XAMPP), numbered SQL migrations |
| API contract | OpenAPI 3.0 (`backend/public/openapi.yaml`) + Swagger UI at `/docs` |
| Tests | PHPUnit 11 (+ mocks), Flutter test + mocktail, Selenium + pytest, Schemathesis |
| CI | GitHub Actions: 4 jobs on every pull request |

Design and UML: [use case](docs/uml/use_case.png), [class diagram A](docs/uml/class_diagram.png),
[class diagram B: patterns](docs/uml/class_patterns.png),
[booking + payment sequence](docs/uml/sequence_book_and_pay.png),
[wireframes](docs/uml/wireframes.png) (sources in `docs/uml/*.puml`).

## Repository layout

```
app/                    Flutter app (lib/core, models, repositories, screens, widgets; test/)
backend/
  public/               index.php front controller, openapi.yaml, docs/ (Swagger UI)
  src/                  Http, Auth, Directory, Appointments, Payments, Events, Notifications
  database/migrations/  000..005 SQL migrations, one per module
  database/seeds/       001_directory.sql (generated from the v1 Dart lists)
  tests/Unit, Integration
e2e/                    Selenium page objects and end-to-end tests (pytest)
docs/uml, docs/screenshots
tools/generate_seed.py  one-off converter from the v1 Dart data to SQL
schemathesis.toml       contract-fuzzing settings (each exception is explained)
.github/workflows/ci.yml
```

## Run it locally (Windows + XAMPP)

1. **Database.** Start MySQL in the XAMPP control panel and create a database
   called `healthfinder` (phpMyAdmin, collation `utf8mb4_unicode_ci`).
2. **Backend.**
   ```powershell
   cd backend
   composer install
   php bin/migrate.php --seed      # tables + 69 doctors / 64 hospitals
   composer serve                  # http://localhost:8000
   ```
   Defaults match a fresh XAMPP (`root`, no password). Override with the
   environment variables `DB_DSN`, `DB_USER`, `DB_PASSWORD`.
3. **API docs.** Open <http://localhost:8000/docs/>. Use *Authorize* with a
   token from `POST /api/auth/login` to try protected operations.
4. **App.**
   ```powershell
   cd app
   flutter pub get
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
   ```
   On the Android emulator the default API address is `http://10.0.2.2:8000`.

Sandbox payment data (no real money moves): any valid bKash wallet pays, wallet
`01700000000` is declined for "Insufficient Balance"; card `4242 4242 4242 4242`
pays, `4000 0000 0000 0002` is declined; "Pay at the chamber" confirms the serial
with the payment pending.

## Tests

| Suite | Command | Result at the last run |
|-------|---------|------------------------|
| PHP unit + integration | `cd backend; vendor/bin/phpunit` (integration needs `TEST_DB_DSN`) | 132 tests, 409 assertions, 92.3 % line coverage (PCOV) |
| Flutter unit + widget | `cd app; flutter test --coverage` | 58 tests, 81.1 % line coverage |
| Selenium E2E | serve the web build on :8080 and the API on :8000, then `cd e2e; pytest` | 8 tests |
| API contract | `st run backend/public/openapi.yaml --url http://localhost:8000 -H "Authorization: Bearer <token>"` | 0 failures (about 1,100 generated cases per run; also runs in CI on every PR) |

Unit tests isolate external dependencies with test doubles: PHPUnit mocks for
repositories (database), `BkashClient` (payment network), `SmsSender` (SMS
provider) and the `Authenticator`; a `FixedClock` fake for time; package:http
`MockClient` and mocktail mocks in Flutter.

## Continuous integration

`.github/workflows/ci.yml` runs on every pull request and on `main`:

1. **backend**: PHPUnit (unit + integration) against a MariaDB 10.11 service, PCOV coverage
2. **flutter**: `flutter analyze` and `flutter test --coverage`
3. **api-contract**: validates `openapi.yaml`, starts the API and runs Schemathesis
4. **e2e**: builds the Flutter web app, serves it with the API and runs Selenium in headless Chrome

## Design patterns

| Pattern | Category | Where | Problem it solves |
|---------|----------|-------|-------------------|
| Factory Method (parameterised) | Creational | `PaymentGatewayFactory` | Pick the gateway for "bkash", "card" or "cash" without `switch` code in `PaymentService`; a new provider is one `register()` call |
| Adapter | Structural | `BkashGatewayAdapter` | bKash speaks create + execute with its own fields and codes; the app speaks `PaymentGateway::charge()` |
| Strategy | Behavioural | `FeePolicy` (`StandardFee`, `FollowUpFee`) | Fee rules change independently of the payment flow |
| Observer | Behavioural | `EventDispatcher`, `InAppNotifier`, `SmsNotifier` | Booking and payment code announce events; notification channels subscribe without being called directly |

The repositories (Repository pattern) and constructor injection in the
composition root (`backend/src/Bootstrap/App.php`, `app/lib/core/app_scope.dart`)
make every external dependency replaceable in tests.

## Git workflow

* `main` is always releasable; work happens on short-lived branches named
  `type/short-description`, where type is `feature`, `fix`, `test`, `docs`,
  `ci` or `refactor` (e.g. `feature/payments`, `docs/openapi-swagger`).
* Commits follow Conventional Commits: `feat(payments): ...`, `test(auth): ... (red)`,
  `fix(api): ...`. TDD shows up in the history as `test ... (red)` followed by
  `feat ... (green)` and an occasional `refactor ...`.
* Every branch is merged through a pull request with review and a green CI
  run; merges use merge commits (`--no-ff`) so each increment stays visible.

## Process model

Incremental: increment 0 (baseline, API skeleton, CI) and then one module per
increment, each ending in a working, demo-able build. See
[the increment plan](docs/uml/increments.png).

## AI assistance

Claude (Anthropic) was used as a pair programmer for code, tests, diagrams and
documentation. Commits it helped write carry a `Co-Authored-By` trailer. All code
was run, tested and reviewed before merging.
