# TYRIOS Field Sales Lite

An offline-capable field-sales CRM demo for the repalogic Flutter assignment.

## Setup

Requires Flutter 3.x with Dart 3.13.4 or newer. The repository uses Dart pub workspaces and Melos.

```sh
dart pub global activate melos
flutter pub get
melos bootstrap
```

Run the Android development flavor from the terminal:

```sh
flutter run --flavor dev --dart-define=APP_FLAVOR=dev
```

In VS Code, select the `repalogic_flutter_assignment` launch configuration and press F5. It is configured to launch the Android `dev` flavor. Choose `TYRIOS Sales (prod)` to launch the production flavor.

The production flavor is available as `--flavor prod --dart-define=APP_FLAVOR=prod`. Flavor identifiers and app names are demo placeholders. Both flavors use the in-process mock API; no real backend keys are needed.

Demo credentials use password `Pass@123`:

- `rep1@tyrios.test`
- `rep2@tyrios.test`
- `manager@tyrios.test`

The mock API seeds 30 leads across the two reps. It expires access tokens after 60 seconds and injects a 10% server-error rate.

## Architecture

The root Flutter app handles composition, routing, localization, app configuration and platform setup. Workspace packages:

- `core_network`: Dio setup, typed API failures, auth token refresh and in-process mock API.
- `core_storage`: secure token storage and Hive lead cache plus durable sync queue.
- `core_localization`: shared ARB resources and generated localization delegates.
- `feature_auth`: auth session model, repository and Cubit.
- `feature_leads`: lead entities, repository/data source, offline queue sync and list Cubit.
- `design_system`: shared theme, colors, buttons and form fields.

Both feature packages use explicit `data`, `domain`, and `presentation` folders. The data layer has remote and local data sources, models, and repository implementations. The domain layer has entities, repository contracts, and use cases. The presentation layer owns screens, widgets, and Cubits. Feature packages do not depend on each other. The mock server checks the token's role claim for list visibility and Won/Lost transitions. The lead repository also rejects a rep's Won/Lost edit before sending it to the API.

When requests receive 401, one pending refresh future is shared by concurrent calls. A successful refresh updates secure storage and retries the request once. Refresh failure clears the session and returns the app to sign-in.

Lead list results are cached in Hive. New and edited leads are written to the local cache and a persistent queue before sync. The client-generated UUID is also the server idempotency key for creates. Connectivity restoration triggers queue processing; failed transient requests remain queued with an incremented retry count.

For HTTP 409, the local edit is kept in the queue and marked as a conflict. The app displays a conflict notice and does not overwrite the newer server version. Resolving the conflict by comparing fields and choosing a version is a follow-up improvement.

## Commands and tests

```sh
melos run analyze
melos run test
```

The CI workflow runs analysis and tests on pushes and pull requests, and builds a release APK for the Android `dev` flavor. Download the `dev-apk` artifact from a successful workflow run. Tests cover token refresh, durable queue conflict handling, lead-list BLoC states, and lead-form validation.

## Status and trade-offs

Implemented: login/session restoration, role-aware lead list, search, pagination, create/edit form, local cache and queue, retry-on-reconnect, flavor setup, shared design widgets, and test/CI scaffolding.

The backend is intentionally in-process and its state resets when the app process restarts. The offline lead cache and queued operations persist across restarts, but server-side demo state does not. The mock JWT is unsigned and must not be used outside this demo. iOS flavor schemes, deep links, and integration-test CI remain follow-up work.

AI tools were used to assist with project scaffolding and implementation. The code and trade-offs should be reviewed and understood before the CTO walkthrough.
# Crash reporting

Crashlytics captures uncaught Flutter framework errors and uncaught asynchronous
errors. Reports contain the exception category and stack trace; exception text is
replaced with a generic message to avoid uploading values that may contain
personal data. The app does not add account identifiers, custom keys, or
user-action breadcrumbs to reports.

To activate reporting, register the Android and iOS app IDs with your Firebase
project and run `flutterfire configure`. Keep the resulting platform config out
of source control when it contains environment-specific project details. Android
Gradle Crashlytics and Google Services plugins activate when a root or flavor
`google-services.json` is present. Firebase initialization is skipped when
platform configuration is missing, so the app can still run without reporting.

