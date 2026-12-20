# TYRIOS Field Sales Lite

An offline-capable field-sales CRM demo for the repalogic Flutter assignment.

## Set up and run the app

Install Flutter with Dart 3.13.4 or newer, Android Studio with an Android SDK, and start an Android emulator (or connect an Android device). This repository uses Dart pub workspaces and Melos.

Check the Flutter installation, resolve dependencies, and install Melos:

```sh
flutter doctor
flutter pub get
dart pub global activate melos
melos bootstrap
```

Run the development flavor on the selected device:

```sh
flutter run --flavor dev --dart-define=APP_FLAVOR=dev
```

Run the production flavor:

```sh
flutter run --flavor prod --dart-define=APP_FLAVOR=prod
```

The Android flavor names and application IDs are demo placeholders. In VS Code, select **Repalogic app (dev)** or **Repalogic app (prod)** in Run and Debug, then press F5. Both configurations pass the required Android flavor and matching `APP_FLAVOR` value.

## Mock API

The app uses an in-process Dio interceptor as its mock backend. No server, API key, or network connection is required, and there is no separate mock API process to start. The flavor selects the configured mock base URL; Dio requests are answered by the interceptor inside the app.

Sign in with any of these demo accounts (password: `Pass@123`):

- `rep1@tyrios.test`
- `rep2@tyrios.test`
- `manager@tyrios.test`

The mock API seeds 30 leads across the two reps. Access tokens expire after 60 seconds; the app refreshes an expired session on startup using the saved refresh token. The mock server injects transient errors to exercise error handling, and lead-list requests retry transient failures. Server-side mock data resets when the app process restarts; the local lead cache and pending sync queue are stored on the device.

## Tests

Run all root and workspace package tests with Melos:

```sh
melos run test
```

Run just the root app tests:

```sh
flutter test
```

Run analysis across the app and packages:

```sh
melos run analyze
```

Tests use Flutter's test runner and local mocks; they do not need an emulator or a running backend. Coverage includes auth token refresh, lead-role validation, sync-queue conflict handling, lead-list Cubit states, and form validation.

## Architecture

The root app composes dependencies, configures routes and localization, and starts platform storage. Workspace packages are grouped by responsibility:

- `feature_auth` and `feature_leads` contain the app features.
- `core_network` provides Dio, API failures, auth interception, and the mock API; `core_storage` provides secure tokens and Hive storage.
- `core_localization` contains shared ARB strings; `design_system` contains shared theme and widgets.

Each feature follows clean architecture. **Data** contains models, local and remote data sources, and repository implementations. **Domain** contains entities, repository contracts, and use cases. **Presentation** contains screens, widgets, and Cubits. The root app wires these layers together; the feature packages do not depend on each other.

**Token refresh:** On startup, auth checks the saved access token. If it has expired, the auth repository uses the saved refresh token and stores the new token pair before completing session restoration. For a later 401, the Dio auth interceptor refreshes once, shares an in-flight refresh between concurrent requests, then retries the original request once. If refresh fails, stored tokens are cleared and the app returns to sign-in.

**Offline sync:** Lead reads use the API and cache results in Hive; cached leads can be shown when a request fails offline. Creating or editing a lead first updates the local cache and persists a sync operation in a Hive queue. When connectivity returns, the lead Cubit asks the repository to process queued operations. Successful operations are removed; transient failures remain queued with an incremented attempt count. A 409 keeps the local edit and marks it as a conflict so it does not overwrite the newer server version. Create operations use the client-generated lead ID for idempotency.

**Conflict strategy:** On HTTP 409, keep the user's local edit in the sync queue, mark the operation as conflicted, and show a conflict notice. Do not apply last-write-wins or discard the local edit. This avoids silently losing offline work and makes the version mismatch visible for follow-up. The app currently flags the conflict but does not provide a merge or resolution flow.

## Commands and tests

```sh
melos run analyze
melos run test
```

Run the offline sync integration test on a connected Android device or emulator:

```sh
flutter test integration_test/offline_lead_sync_test.dart -d <device-id>
```

The integration test signs in, switches the fake connectivity state offline, creates a lead, reconnects, and verifies that the queued operation is removed and the lead appears in a fresh repository read. The CI workflow runs analysis and the package/root unit and widget tests on pushes and pull requests; it does not currently run this device integration test. A separate CI job builds a release APK for Android `dev`; download the `dev-apk` artifact from a successful workflow run.

## Completed and skipped features

### Completed

- Layered `data`, `domain`, and `presentation` architecture for authentication and leads, with BLoC/Cubit state management, Dio networking, and `go_router` navigation.
- Demo sign-in with rep and manager roles, persisted sessions, expired-token refresh, and logout confirmation.
- Role-aware lead listing with search, pagination, lead creation and editing, form validation, and status restrictions.
- Hive lead cache and persistent offline sync queue, reconnect-triggered sync, transient retry handling, and visible HTTP 409 conflict notices that preserve local edits.
- Shared design-system widgets, app configuration, Android `dev` and `prod` flavors, and localized resources.
- `tyrios://leads/{id}` deep links that open a lead and retain the destination through sign-in.
- A Kotlin/Swift MethodChannel returning device model, OS version, and app version, plus a settings screen for local profile details, profile photo, language, and light/dark theme preferences.
- Firebase Crashlytics handlers for uncaught Flutter and asynchronous errors. Reports use generic exception descriptions and do not attach account IDs, custom user keys, or action breadcrumbs.
- Unit and widget tests, an offline lead-sync integration test, and CI analysis/test jobs plus a dev-flavor APK build job.

### Skipped or left as follow-up

- A real backend: the current API is an in-process demo mock, and its server-side data resets when the app process restarts. The mock JWT is unsigned and is not suitable for production.
- A conflict merge/resolution flow: the app keeps and flags the local edit but does not compare fields or let a user choose a final version.
- iOS flavor schemes and running the device integration test in CI. The integration test is available as a local device/emulator command above.

## Use of AI tools

AI tools assisted with interpreting the assignment, planning and scaffolding the package architecture, implementing and refining app features, preparing tests and CI configuration, troubleshooting analyzer/build/runtime issues, and editing this documentation. Generated suggestions were checked against the project and adjusted during implementation; the architecture choices, demo limitations, and remaining work are documented above. The author should be able to explain and maintain each part of the submitted code.

## Crash reporting

Crashlytics captures uncaught Flutter framework and asynchronous errors when Firebase platform configuration is available.
Reports use generic exception descriptions and associated stack traces. The app
does not attach account identifiers, custom keys, or action breadcrumbs; Firebase
may still collect its standard diagnostic metadata.

To use a different Firebase project, configure its Android and iOS app IDs with
`flutterfire configure`. Android Gradle Crashlytics and Google Services plugins
activate when a root or flavor `google-services.json` is present. The CI dev APK
job sets `ENABLE_FIREBASE=false`, so that artifact is built without Firebase
Crashlytics activation.
