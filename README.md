
# CampusLost

Campus lost and found application for university students

CampusLost helps university students report lost and found items,
browse item reports, submit claims, and coordinate item recovery
with campus custodians.

## Screenshots

The following Android screenshots are historical user-testing
evidence of the PR #44 usability improvements, not screenshots
of every screen in the final integrated app. The report-form
image (`other-report.png`) illustrates UT-02 before the later
PR #46 campus-filter changes.

| Registration guidance | Item category selection | Report form |
| --- | --- | --- |
| ![Password guidance](docs/screenshots/password-guidance.png) | ![Other category selection](docs/screenshots/other-category.png) | ![Report form](docs/screenshots/other-report.png) |

See [USER_TEST.md](USER_TEST.md) for the associated
usability findings, corrections and verification evidence.

## Project Status

Final milestone implementation and submission verification.

CampusLost is a feature-first Flutter application for
students and authorized campus custodians.

### Implemented features

- University email registration, authentication and
  email verification.
- Lost and Found item reporting with photo support.
- Consent-based, on-device AI category suggestions.
- Linked Lost and Found reports with possible-match
  identification.
- Searchable Feed, category and campus filters, item
  details and campus location lookup.
- Private ownership claims and claim-status tracking.
- Custodian receipt, claim approval, rejection and
  item-return workflows.
- Cached offline Feed browsing, local report drafts,
  persistent draft photos and manual submission after
  reconnecting.
- Theme persistence, cache management and accessibility
  support.
- Separate Android development and production flavours.

Firebase-backed workflows have been exercised using
the local Firebase Emulator Suite.

The production backend, final signed release and
submission verification status are documented in
[RELEASE.md](RELEASE.md).

Current limitations are listed below.

## Technology Stack

| Technology | Purpose |
| --- | --- |
| Flutter | Cross-platform application development |
| Dart | Application programming language |
| Riverpod | State management and dependency injection |
| GoRouter | Navigation and authentication redirects |
| Freezed | Immutable domain models |
| Drift / SQLite | Local persistence |
| SharedPreferences | Local application settings |
| Dio | REST API communication |
| Firebase Authentication | Remote user authentication |
| Cloud Firestore | Remote application data |
| Firebase Emulator Suite | Local backend development and testing |
| Firebase Storage | Report photo storage |
| Google ML Kit | On-device image labelling and category suggestions |

## Prerequisites

Install the following before running the project:

- Flutter 3.47.7
- Dart 3.13.5 (included with Flutter)
- Git
- Android Studio and Android SDK
- Android emulator or Android device

For local Firebase development, also install:

- Node.js and npm
- Firebase CLI
- Java JDK compatible with the Firebase Emulator Suite

The Firebase Emulator Suite was verified using Firebase CLI
15.40.0 and OpenJDK 25.0.4.

Verify your Flutter environment:

```bash
flutter --version
flutter doctor -v
```

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/naomikassaye/campus_lost.git
cd campus_lost
```

### 2. Install dependencies

```bash
flutter pub get
```

Generated Dart files are committed to the repository.
Code generation is not normally required for a clean clone.

When modifying models that require code generation, run:

```bash
dart run build_runner build
```

### 3. Check available devices

```bash
flutter devices
```

If an Android emulator is not running, list available emulators:

```bash
flutter emulators
```

Launch an emulator using its listed ID:

```bash
flutter emulators --launch <emulator-id>
```

Run `flutter devices` again to obtain its device ID.

### 4. Run the application

For Android development, start the local Firebase Emulator Suite using the steps below. Then run:

```bash
flutter run --flavor development -d emulator-5554
```

Replace `emulator-5554` with the actual Android device ID.

Production Firestore rules have not yet been deployed. Use the development flavour for normal development and testing.

Firebase is configured for Android only. Other platforms retain the existing mock-backed authentication and repository workflow.

## Firebase Configuration

The production Firebase project currently uses the Spark (free) plan.

| Setting | Value |
| --- | --- |
| Production project | campuslost-aau |
| Development emulator project | demo-campuslost |
| Authentication | Email/password |
| Database | Cloud Firestore |
| Production database location | africa-south1 |

The Firebase CLI defaults to the isolated `demo-campuslost`
project. Production deployment must explicitly select
`--project production` to target `campuslost-aau`.

Production release signing was implemented in F-N4 and
the integrated signed APK was verified on the Android
emulator at `654d68b`. Production backend deployment and
workflow verification remain outstanding.

### Android flavours

| Setting | Development | Production |
| --- | --- | --- |
| Flavour | development | production |
| Application ID | et.edu.aau.campuslost.dev | et.edu.aau.campuslost |
| Launcher name | CampusLost Dev | CampusLost |
| Firebase Authentication | Local emulator | Real Firebase |
| Cloud Firestore | Local emulator | Real Firestore |
| REST endpoint | http://10.0.2.2:8787 | https://nominatim.openstreetmap.org |
| Cleartext HTTP | Permitted for local testing | Disabled |

Both flavours can be installed on the same Android device.

Android builds require an explicit `development` or
`production` flavour.

The previous `USE_FIREBASE_EMULATOR` flag is no longer
supported. Passing it with either flavour causes a
configuration error.

`FIREBASE_EMULATOR_HOST` can only be supplied with the
development flavour. Production rejects emulator-specific
configuration before Firebase initialization.

The development flavour initializes the isolated `demo-campuslost` project. It does not require production Firebase credentials.

The production flavour initializes Firebase using `lib/firebase_options.dart`.

The following configuration files are included in the repository:

- `lib/firebase_options.dart`
- `lib/core/config/app_environment.dart`
- `.firebaserc`
- `firebase.json`
- `firestore.rules`
- `android/app/build.gradle.kts`

Firebase is initialized explicitly from Dart rather than through the native Google Services Gradle plugin. A clean clone does not require running `flutterfire configure` again with the existing configuration.

Never commit service-account private keys, passwords, signing credentials or other sensitive credentials.

## Local Firebase Development

### 1. Install Firebase CLI

```bash
npm install -g firebase-tools@15.40.0
firebase --version
java -version
```

Java 25 was used for local verification and is configured
in continuous integration for Firestore emulator testing.

### 2. Start the Firebase emulators

From the project root:

```bash
firebase emulators:start --only auth,firestore,storage --project demo-campuslost
```

Keep this terminal running during development.

| Service | Host port |
| --- | --- |
| Firebase Authentication | 9099 |
| Cloud Firestore | 8081 |
| Firebase Storage | 9199 |
| Emulator Suite UI | 4000 |
| Local REST test server (F-M3) | 8787 |

F-N3 uses the isolated bucket `gs://demo-campuslost.appspot.com` in
development. Production uses the bucket in Firebase options; provisioning,
billing approval, deployment and production verification are still required.

Report photos are captured or selected locally, then uploaded on explicit
submission (not when selected or analysed by ML Kit). Found reports require a
photo; Lost reports can omit it. JPEG, PNG and WebP up to 5 MiB are accepted.
The existing `imageUrl` field stores a relative Storage object path instead of
a device path or public download URL. The app retrieves bytes through the
authenticated Storage SDK. Signed-in users may read item photos; do not
include real ID details, private proof, faces or other sensitive information.

Upload failure preserves the form and photo. Retrying an unchanged report
in the same screen session reuses a confirmed upload and stable item ID.
An ambiguous upload/write or abandoned/edited submission can leave an
unreferenced object; automated cleanup and cross-restart retry are not yet
implemented. Do not delete such objects without checking Firestore references.
The Android system camera intent and photo picker handle access without
requesting broad storage permissions. Camera and gallery cancellation
have distinct user-facing messages. Denied, blocked, restricted and
unavailable-camera outcomes are covered by automated tests.

Submission, upload retry and report persistence are managed by the
Riverpod notifier.

Android lost-photo recovery uses `retrieveLostData()` at startup.
Recovered photos are associated with the original authenticated user
and restored when Report Item is opened.

Camera and gallery selection, cancellation, replacement, removal,
submission and activity-recreation recovery were verified on the
Android emulator. Physical-device permission outcomes and complete
process-death recovery remain unverified.

Run the Storage rules suite independently (stop other emulator instances first):

```bash
npm ci --prefix tool/firestore_rules_tests
firebase emulators:exec --only storage --project demo-campuslost "npm --prefix tool/firestore_rules_tests run test:storage"
```

Open the Firebase Emulator Suite UI at http://127.0.0.1:4000.

### 3. Run the development flavour

Open a second terminal.

```bash
flutter devices
flutter run --flavor development -d emulator-5554
```

The Android emulator uses `10.0.2.2` to access services running on the development computer.

Development Firebase connections are configured before the application starts.

Campus map lookup in development needs the local REST server. Start it in another terminal and keep it running:

```bash
node tool/campus_rest_server/server.mjs
```

See [tool/campus_rest_server/README.md](tool/campus_rest_server/README.md) for requests, failure modes, port conflicts and physical devices.

### 4. Build Android APKs

```bash
flutter build apk --debug --flavor development
flutter build apk --debug --flavor production
```

The APKs are generated under `build/app/outputs/flutter-apk/`.

The production flavour has been verified to build and
initialize `campuslost-aau`. The integrated signed production
APK at revision `654d68b` was built, signature-verified,
installed and launched on the Android emulator.

Production email verification delivery, security rules
deployment and production Storage access remain outstanding.
Final-tag CI and publication of the verified APK remain
separate submission tasks. See [RELEASE.md](RELEASE.md).

The production debug APK is not the signed release artifact.

### Physical Android Devices

The development backend host can be overridden:

```bash
flutter run --flavor development -d <device-id> --dart-define=FIREBASE_EMULATOR_HOST=<host-ip>
```

Physical-device connectivity requires appropriate local network binding and firewall configuration. It has not yet been verified.

Do not expose the Firebase emulator or local REST server ports to public networks. Use synthetic accounts and test data only.


## Test Accounts

Cloud Firebase accounts and local emulator accounts are separate.
Cloud accounts are not automatically copied into the Emulator Suite.

For local Android testing:

1. Start the Authentication and Firestore emulators.
2. Launch CampusLost using the development flavour.
3. Register a synthetic student account through the application.
   The app shows **Verify your email**. The emulator terminal prints a
   verification link; open it on the development computer, then tap
   **I have verified my email**.
4. For custodian testing, register and verify another synthetic account,
   then grant it the `custodian` custom claim:

       node tool/admin/set_custodian.mjs custodian@aau.edu.et

5. Sign out and sign in again to receive the claim.

The `role` field in the user profile grants no privileges. Ordinary
users cannot set custom claims. For production, a project administrator
follows the instructions at the top of `tool/admin/set_custodian.mjs`.

Use disposable test credentials and never commit passwords.

Android uses Firebase-backed repositories when Firebase is
initialized. Other platforms retain the mock-backed development
workflow.

## Email verification

New accounts receive a verification email from Firebase Authentication.
Until the link is opened, the app only offers to check again, resend the
email or sign out. The user profile is created after verification.

Accounts created earlier see the same screen at their next start and can
request the email there. In production, delivery to AAU mailboxes must be
tested with a real account before release.

## Story 4 device test

This test needs an Android emulator or phone. From the project root:

```bash
firebase emulators:exec --project demo-campuslost --only auth,firestore,storage "flutter test integration_test/found_match_test.dart --flavor development"
```

On a physical phone, first run `adb reverse` for ports 9099, 8081 and 9199, and add `--dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1` to the `flutter test` command.

## Story 8 — Offline workflow integration test

Start an Android emulator and stop any existing Firebase
emulator sessions before executing:

```bash
firebase emulators:exec --project demo-campuslost --only auth,firestore,storage "flutter test integration_test/offline_workflow_test.dart --flavor development"
```

The test uses Firebase Authentication, Firestore and Storage
emulators, an isolated file-backed Drift database and a
synthetic image supplied through a fake image picker.

The fake picker replaces only native image selection.
Application draft storage, local image persistence,
Firebase Storage uploads and Firestore operations use
the actual implementations.

The integration test verifies:

- Online Feed loading and local item caching.
- Feed access when Firestore connectivity is unavailable.
- Found-report draft creation with a synthetic photo.
- Explicit Save Draft button persistence.
- Local photo-file persistence independently of the
  original picker fixture.
- Draft field and photo recovery after database reopening
  and application reinitialization.
- Successful submission after reconnecting to Firestore.
- Exactly one matching report on the Firestore server.
- Valid photo-reference format and actual Storage upload.
- Downloaded image bytes matching the original fixture.
- Draft removal after successful submission.

To isolate the Save Draft interaction from automatic
saving, the test removes the previously auto-saved
database row as test setup while retaining the form and
photo. It confirms the row is absent before tapping
Save Draft and verifies that the expected row is
recreated afterward.

The test does not directly invoke `saveDraftNow()`.

The Story 8 Android integration test passed as part of
the seven-suite integrated device test run on
30 December 2026 at revision `654d68b`.

Verification of the final submission revision remains
separate.

### Firebase emulator test-data cleanup

Each test run uses a uniquely identified synthetic
account and tracks the Firestore reports and Storage
photo created during execution.

The `finally` block performs targeted cleanup of:

- Uploaded test photos.
- Synthetic Lost and Found report documents.
- The test user's Firestore profile.
- The Firebase Authentication test account.
- Pending local submission information.
- Temporary database and image files.

Cleanup also attempts to recover references from
partially completed submissions before removing
the associated resources.

Firestore document deletion uses emulator-only
administrative access, guarded by the development
flavour and demo Firebase project identifier.

The cleanup does not perform a global emulator wipe.
Cleanup failures are reported as integration test
failures.

On 30 December 2026, the Android integration test
including the updated cleanup completed successfully
at revision `7cd1a87`.

This verifies successful execution of the cleanup
logic during the tested workflow. Independent
post-cleanup inspection and recovery from every
possible interruption were not performed.

### Failure-path and retry evidence

Complementary regression coverage is provided by:

| Test file | Verified behaviour |
| --- | --- |
| `report_draft_submit_test.dart` | Failed submission retains the draft and form |
| `report_item_screen_test.dart` | Failed photo upload preserves the form and photo; retry saves the photo reference |
| `firestore_item_repository_test.dart` | Retrying with the same submission identifier does not duplicate a report |
| `pending_submission_test.dart` | Submission identifier is reused after provider reinitialization |

These tests use fakes or in-memory dependencies and
provide separate regression evidence rather than a single
end-to-end device failure-and-recovery scenario.

### Verification results

| Verification | Result |
| --- | --- |
| Original Android integration test | Passed at `defb228` |
| Updated test implementation | `88da09e` |
| Verification date | 30 December 2026 |
| Updated Android integration test | 1 passed |
| Targeted regression tests | 21 passed |
| Flutter static analysis | No issues found |

The Android integration workflow runs the Story 4 and
Story 8 integration tests and explicitly propagates
script failures.

### Verification limitations

Production Firebase access and previously exported test
data are not required. The test does not wipe existing
Firebase emulator records.

Offline conditions are simulated by disabling Firestore
network access rather than disconnecting the entire
Android device.

Application reinitialization is tested by disposing the
widget and provider tree and reopening the database.

Full Android process-death recovery and native gallery
interaction are outside the scope of this integration
test.

Integrated device verification passed at revision `654d68b`.
Verification of the final submission revision remains pending.

## REST Integration

CampusLost uses OpenStreetMap Nominatim to provide approximate campus locations on the Item Details screen supporting user story 5.

The production flavour sends campus lookup requests to
Nominatim. The Android development flavour uses the configured
local REST endpoint instead, served by
`tool/campus_rest_server`. Its place names start with `[TEST]`
and its coordinates are approximate fixtures.

The integration uses Dio for HTTP requests, a DTO for response
parsing and mapping, and the `PlaceRepository` interface to
separate the presentation layer from the external service.

Automated repository wiring tests verify that development
uses the local REST endpoint and production uses the public
HTTPS endpoint. These tests intercept HTTP requests and
do not require external network access.

### Supported campuses

| Campus | OpenStreetMap ID |
| --- | --- |
| 4 Kilo (College of Natural Sciences) | W798392118 |
| 5 Kilo (AAiT) | W1022621905 |
| 6 Kilo (Main Campus) | W44049500 |

The service uses the Nominatim `/lookup` endpoint with a
predefined public campus ID.

Example request:

```text
https://nominatim.openstreetmap.org/lookup?osm_ids=W798392118&format=jsonv2
```

The request is initiated when the user selects **Find campus
on map**. Unsupported locations do not trigger a lookup.

The map section handles loading, empty results, errors and
manual retry. Successful results are cached in memory by
campus using `FutureProvider.family`. Users can open the
returned coordinates in OpenStreetMap at zoom level 18.

### Nominatim usage policy

The HTTP User-Agent identifies the application:

```text
CampusLost/1.0 (campus lost and found app)
```

The implementation includes:

- User-initiated requests.
- Request spacing of at least one second per service instance.
- In-memory caching by campus.
- No automatic retries or autocomplete requests.
- OpenStreetMap contributor attribution.
- No transmission of user-entered report location text or
  personal details in lookup requests.

### Switching the production service

The policy requires that an app can change service without a
software update. Production reads the address from the
Firestore document `config/placeService`, string field
`baseUrl`. No client can create, change, delete or list it.

**Freshness:** the document is read from the Firestore server
before every lookup request, never from the local cache. A
campus result already on screen stays in memory until the app
restarts and causes no further request.

**Failure:** if the document cannot be read within 5 seconds, is
missing or holds an unacceptable address, no lookup request is
sent. The map section shows an error with Retry.

**Accepted addresses:** HTTPS with a public host name. IP
addresses, `localhost`, single-label and local-network names,
credentials, queries and fragments are rejected. Redirects are
not followed. Names are not resolved through DNS, so a public
name pointing to a private address is not detected.

**Release step:** deploy the rules and create the document with
`baseUrl` set to `https://nominatim.openstreetmap.org`. Until
then the production map shows an error. To stop all lookups,
delete the field. A replacement service receives the same public
campus ID, so update PRIVACY.md before switching.

The public Nominatim usage policy limits aggregate application
traffic to one request per second. The app enforces this only
per instance. Application-wide rate limiting remains a
production release consideration under F-N4.

### Verification

The REST integration is covered by repository tests, widget
tests, an item details retry flow test, server tests
(`node --test tool/campus_rest_server/server.test.mjs`) and a
Flutter smoke test that sends real HTTP to the local server.
The smoke test needs `node` on PATH.

Live Nominatim responses for all three campus IDs and external
OpenStreetMap navigation were verified on an Android emulator.
Unsupported location handling was also verified.

## Firestore Data Model

User profile documents are stored under:

```text
users/{uid}
```

The document ID must match the corresponding Firebase
Authentication UID.

| Field | Type |
| --- | --- |
| fullName | string |
| email | string |
| role | string |
| createdAt | timestamp |

Supported roles:

- `student`
- `custodian`

The profile `role` is display data only. Custodian privileges come from
the `custodian: true` Firebase Authentication custom claim, set by an
authorized administrator.


### Place service configuration

Document path: `config/placeService` (required for production map lookup)

| Field | Type |
| --- | --- |
| baseUrl | string: HTTPS address |

### Item reports

Document path: `items/{itemId}`

| Field | Type |
| --- | --- |
| type | string: lost or found |
| title | string |
| description | string |
| category | string: keys, ids, calculators, chargers or other |
| location | string |
| handoverPoint | optional string or null |
| imageUrl | optional string or null |
| reporterId | string: Firebase Authentication UID |
| createdAt | timestamp |
| status | string: open, held, claimed or returned |
| matchedItemId | optional string: on a found report, the ID of the lost report it was linked to |

`matchedItemId` can only be set when a found report is created, and only to an open lost report by another user. It cannot be changed or removed afterwards. The owner of the lost report sees a "Possible match" badge in My Activity (pull down to refresh).

### Claim requests

Document path: `claims/{claimId}`

| Field | Type |
| --- | --- |
| itemId | string |
| claimantId | string: Firebase Authentication UID |
| claimantName | string |
| message | string |
| status | string: pending, approved or rejected |
| createdAt | timestamp |

Item and claim document IDs supply the domain model IDs. A claim ID is
`{itemId}_{claimantId}`, so each user can claim an item once. Enum values
are stored by name.

Items move from `open` to `held` (custodian confirms receipt), then
`claimed` (claim approved) and `returned`.

### Firestore Security Rules

Application-specific authorization rules are defined in
`firestore.rules`.

The rules enforce:

- Access only for `@aau.edu.et` accounts with a verified email address,
  in both Firestore and Storage.
- Ownership of user profiles and of newly created reports.
- Custodian actions only with the `custodian` custom claim.
- The `open`, `held`, `claimed`, `returned` item order.
- One winning claim per held item, recorded in `approvals/{itemId}`.
- One claim per user and item, never on the user's own report.
- Claimant-only or custodian access to claim documents.
- Valid `matchedItemId` links to another user's open lost report.
- Required fields, field types and status values.
- Default denial for everything else.

Students must query claims using their own claimant ID.
Custodians may retrieve all claims.

Run the rules tests below. Production deployment remains pending review.

## Architecture

CampusLost uses a feature-first Flutter architecture with
presentation, domain and data layers. Riverpod manages
application state, go_router manages navigation, and
Freezed provides immutable models.

Repository and service interfaces separate application
logic from external data sources and device services.

```mermaid
flowchart TD
    UI["Flutter screens and widgets"]
    Router["go_router navigation"]
    State["Riverpod providers and controllers"]
    Domain["Domain models and repository interfaces"]

    UI --> Router
    UI --> State
    State --> Domain

    Domain --> Auth["Authentication repository"]
    Domain --> Items["Cached item repository"]
    Domain --> Claims["Claim repository"]
    Domain --> Drafts["Report draft storage"]
    Domain --> Places["Place repository"]
    Domain --> Photos["Photo repository"]
    Domain --> Settings["Settings repository"]
    Domain --> Device["Image picker service"]
    Domain --> AI["Image labelling service"]

    Auth --> FirebaseAuth["Firebase Authentication"]
    Items --> Firestore["Cloud Firestore"]
    Items --> Drift["Drift / SQLite"]
    Claims --> Firestore
    Drafts --> Drift
    Drafts --> Files["Local photo files"]
    Places --> REST["REST service"]
    Photos --> Storage["Firebase Storage"]
    Settings --> Preferences["SharedPreferences"]
    Device --> Camera["Camera / Gallery"]
    AI --> MLKit["On-device ML Kit"]

    REST --> Production["Production: Nominatim"]
    REST --> Development["Development: local test server"]
```

### Data flow

1. A user interacts with a Flutter screen.
2. A Riverpod provider or controller processes the action.
3. The provider invokes a repository or service interface.
4. The corresponding implementation accesses Firebase,
   local persistence, the REST service or a device feature.
5. The resulting state is reflected in the interface.

Firebase security rules enforce backend authorization
independently of client-side navigation and interface
restrictions.


## Project Structure

    lib/
      app.dart
      main.dart
      firebase_options.dart
      core/
        config/
        errors/
        firebase/
        router/
        theme/
        widgets/
      features/
        auth/
        claim/
        feed/
        image_labelling/
        item_details/
        my_activity/
        profile/
        report_item/
        review_claims/

    test/
      accessibility/
      core/
      features/
      flows/
      tool/

    integration_test/

    tool/
      admin/
      campus_rest_server/
      coverage_summary.dart
      firestore_rules_tests/
      training/

    android/
    firebase.json
    firestore.rules
    storage.rules
    ACCESSIBILITY.md
    AI_FEATURE.md
    AI_USAGE.md
    DECISIONS.md
    MILESTONE.md
    PRIVACY.md
    README.md
    RELEASE.md
    USER_TEST.md

This is a simplified overview of the integrated project.

Feature modules separate domain contracts, data implementations
and presentation logic where applicable.

## Local Persistence and Offline Behaviour

Drift/SQLite stores recently retrieved item reports locally.
The cached repository attempts remote reads first and uses
available cached items when a network failure occurs.

When cached items are unavailable, the Feed displays an error
and retry action.

Successful remote mutations update the local cache. Version
checks and serialized cache writes protect against stale
responses overwriting newer confirmed mutations.

SharedPreferences stores the theme preference across restarts.

Clearing cached data removes locally cached items without
deleting remote Firestore records or resetting the theme.

Report drafts are saved locally and can be restored after
application reinitialization. Users can complete a draft
while offline and submit it after reconnecting.

Automatic offline report submission and offline claim
synchronization are not implemented.

## Testing and Code Quality

Install dependencies before running the following checks.

### Final milestone integrated verification

Independent verification was performed on 30 December 2026
at revision `654d68b`.

| Check | Result |
| --- | --- |
| Flutter static analysis | No issues found |
| Automated Flutter tests | 743 passed, 0 failed |
| Line coverage | 77.90% (3,133 of 4,022 lines) |
| Firestore security rules tests | 111 passed, 0 failed |
| Storage security rules tests | 6 passed, 0 failed |
| Android integration suites | 7 passed, 0 failed |
| Integrated signed production APK | Built, signature-verified, installed and launched on Android emulator |
| Final-tag CI and release attachment | Pending |

The Firebase rules and Android integration tests were executed
against local emulators, not production services. The device
test run completed successfully, with an ADB uninstall
failure, a Drift multiple-database-instance warning and a
SQLite cache-clearing failure recorded for follow-up. See
[RELEASE.md](RELEASE.md).

These results apply to the stated integrated revision.
Historical verification results below are retained for
traceability.

See [MILESTONE.md](MILESTONE.md) and
[RELEASE.md](RELEASE.md) for detailed verification evidence
and outstanding release requirements.

### Static analysis

```bash
flutter analyze --fatal-infos
```

### Automated tests

```bash
flutter test
```

### Test coverage

```bash
flutter test --coverage
```

Coverage output is generated at:

```text
coverage/lcov.info
```

### Firebase Bootstrap Verification

The shared foundation and Firebase bootstrap were verified with:

- Flutter 3.47.7 and Dart 3.13.5
- Zero static analysis issues
- 104 passing automated tests
- Successful Android debug build and installation
- Successful Firebase initialization
- Successful local Firebase Authentication account creation
- Successful Firestore emulator connection
- Expected rejection of unauthorized Firestore reads
- Successful temporary test account deletion

The temporary connectivity diagnostic was removed after
verification.

These results describe the Firebase bootstrap stage,
not the final integrated Milestone 2 submission.

### Firestore Security Rules Tests

The security rules tests are located in:

```text
tool/firestore_rules_tests/
```

They use the Firebase JavaScript SDK and the official
Firebase Rules Unit Testing library, independently of
the Flutter test suite.

Prerequisites:

- Node.js and npm
- Java
- Firebase CLI

Verified development environment:

- Node.js 24.13.0
- npm 11.6.2
- Java 25.0.4
- Firebase CLI 15.40.0
- Firebase JavaScript SDK 13.5.1
- Firebase Rules Unit Testing 6.0.0

Install the locked testing dependencies from the project root:

```bash
npm --prefix tool/firestore_rules_tests ci
```

Run the security tests using the local Firestore emulator:

```bash
firebase emulators:exec --only firestore --project demo-campuslost "npm --prefix tool/firestore_rules_tests test"
```

On Windows, if npm script resolution causes problems, run:

```powershell
firebase emulators:exec --only firestore --project demo-campuslost "npm.cmd --prefix tool/firestore_rules_tests test"
```

The Firestore emulator must be available on port 8081.
The command starts and stops the emulator automatically.

The tests use synthetic accounts and documents under
the isolated demo-campuslost project. Production data
and credentials are not required.

### Firestore Security Verification

Integrated verification on 22 December 2026:

- Security rules tests passed: 58.
- Failed tests: 0.
- Skipped tests: 0.

The suite includes two additional tests covering atomic claim
approval and rollback when a batched operation is rejected.

The application approves the selected claim, rejects retrieved
competing pending claims and updates the item status using a
Firestore write batch.

These tests verify local authorization and the tested atomic
batch operations. Production deployment remains pending.
Concurrent claim creation and approval consistency require
further consideration.

Permission-denied messages are expected during negative tests.

### Clean-clone Milestone 2 Verification

Verified on 22 December 2026:

| Check | Result |
| --- | --- |
| Flutter automated tests | 279 passed |
| Accessibility tests (included in Flutter total) | 42 passed |
| Firestore security rules tests | 58 passed |
| Static analysis | No issues found |
| Lines covered | 1,849 of 2,364 |
| Line coverage | 78.21% |

To generate the coverage summary:

    flutter test --coverage
    dart run tool/coverage_summary.dart

Manual testing on the Android emulator with the local Firebase
backend confirmed:

- Registration, sign-in and Firestore profile creation.
- Item reporting, Feed integration and item details.
- Claim submission and duplicate claim prevention.
- Custodian approval and item return.
- Session restoration and theme persistence.
- Offline Feed browsing under tested emulator conditions.
- Cache clearing, network recovery and remote data preservation.

See ACCESSIBILITY.md for the first-pass accessibility audit.

These results were recorded from a clean clone at commit
d5d7804. The original integrated run recorded 1,848 covered
lines and 78.17% coverage. The clean-clone run recorded
1,849 covered lines and 78.21% coverage.

Subsequent changes in the Milestone 2 documentation PR
were documentation only.

These results are historical and do not represent
verification of the final milestone application.

## Integration tests

> **Warning: these tests permanently delete all accounts and documents in the
> running Auth and Firestore emulators.** Never point them at emulators that
> hold the presentation or demo data. Stop those emulators first, and start
> fresh ones without `--import` or `--export-on-exit`.

```bash
firebase emulators:start --only auth,firestore,storage --project demo-campuslost
node tool/campus_rest_server/server.mjs
flutter test integration_test --flavor development -d emulator-5554 --dart-define=WIPE_EMULATORS=true
```

Run the first two commands in their own terminals. Without the
`WIPE_EMULATORS` flag the shared harness refuses to start. Shared helpers are
in `integration_test/support/harness.dart`.

See [docs/F-M4_MIGRATION.md](docs/F-M4_MIGRATION.md) for existing custodians
and claims.

## Continuous integration

CampusLost uses GitHub Actions to run automated quality checks through `.github/workflows/ci.yml`.

The workflow runs on pull requests targeting `main`, pushes to `main`, pushes of the `final` tag and manual workflow requests.

It contains two jobs:

- Flutter dependency lockfile verification, Dart formatting, pull request whitespace checks, static analysis, dedicated accessibility runs at 360dp and 900dp, automated tests and line coverage verification.
- Campus REST server tests (`node --test tool/campus_rest_server/server.test.mjs`), Firestore rules tests and Storage rules tests (`test:storage`) against the local Firebase emulators.

The separate `.github/workflows/story4-device.yml` workflow
runs Story 4 and Story 8 Android integration tests using
the Auth, Firestore and Storage emulators. It runs on pull
requests targeting main, pushes of the final tag and manual
requests; it does not trigger on ordinary main pushes. The
full seven-suite local integration run is documented above.

The workflow uses Flutter 3.47.7. The Firestore test job uses Node.js 24.13.0, Java 25 and Firebase CLI 15.40.0.

The minimum line coverage requirement is 60%. Coverage is calculated from the lines recorded in `coverage/lcov.info`, including generated files when present. Files not represented in the coverage report are not counted.

Coverage reports are available as workflow artifacts.

The Flutter checks can also be run locally:

```sh
flutter pub get --enforce-lockfile
flutter analyze --fatal-infos --no-pub
flutter test --coverage --no-pub
dart run tool/coverage_summary.dart
git diff --check
```

To check Dart formatting using Bash:

```sh
git ls-files -z -- \
  ':(glob)lib/**/*.dart' \
  ':(glob)test/**/*.dart' \
  ':(glob)tool/**/*.dart' \
  ':(exclude,glob)**/*.freezed.dart' \
  ':(exclude,glob)**/*.g.dart' \
  ':(exclude)lib/firebase_options.dart' \
  | xargs -0 dart format --output=none --set-exit-if-changed
```

The Firestore tests use the isolated `demo-campuslost` project and do not require access to production Firebase data.

The two CI jobs and the Android integration workflow must
pass before merging, together with peer review. Final-tag
CI must be verified separately. This is a team policy and
is not automatically enforced through branch protection.
## Troubleshooting

### Java is not recognized

Ensure that JAVA_HOME points to an installed JDK and that
the JDK's bin directory is included in PATH.

Android Studio includes a bundled JDK that can be used
for Firebase emulator development.

Restart the terminal after changing environment variables.

### Android emulator is not detected

Run:

```bash
flutter emulators
flutter devices
```

Launch an available emulator and wait until it finishes
starting before running the application.

### Firebase emulator connection fails

Check that the Firebase Emulator Suite is running and
that ports 9099 and 8081 are available.

Use the Android emulator host `10.0.2.2`, not `localhost`.

Ensure the application uses the development flavour and
the Firebase Emulator Suite runs under demo-campuslost.

### Firestore returns permission-denied

Check whether the application is using the production
Firebase project or the local emulator.

The application-specific rules have passed local emulator
tests. Production rules remain restricted until the reviewed
rules are deployed.

Confirm that:

- The user is authenticated.
- The user's Firestore profile exists.
- The profile has the correct role.
- Student claim queries are restricted to the authenticated UID.
- Documents match the required fields and types.
- The attempted status transition is permitted.

Permission-denied responses are expected for prohibited
operations and negative security tests.

Do not disable security rules to bypass these errors.
### Dependency resolution

Use the committed `pubspec.yaml` and `pubspec.lock`.

Do not downgrade packages or introduce dependency overrides
without coordinating with the team.

## Privacy and Security

- Firebase Authentication manages cloud user credentials.
- Passwords must not be stored in Firestore.
- Firestore access is controlled through security rules.
- Custodian privileges require authorized assignment.
- Cleartext HTTP access is restricted to the Android development flavour.
- Service account private keys must not be committed.
- Submitted item photos use Firebase Storage; unsubmitted photos stay local.
- Storage security rules passed all six tests during
  integrated local emulator verification. Production
  Storage access and deployment remain outstanding.

Further details about data collection, storage, third-party
services, retention and deletion are documented in
[PRIVACY.md](PRIVACY.md).

## Development Workflow

- Create feature branches from the appropriate shared baseline.
- Submit changes through pull requests.
- Obtain peer review before merging.
- Use merge commits rather than squash merges.
- Do not merge your own pull request.
- Keep `main` buildable.
- Preserve the `m1` and `m2` milestone tags.
- Commit required generated source files.
- Document significant technical decisions and AI assistance.

### Current Limitations

- Firebase is configured for Android. Other platforms
  retain the mock-backed development workflow.
- Deployment and verification of the final production
  Firebase configuration remain outstanding.
- Production Cloud Storage is unavailable under the
  selected Spark billing configuration. This affects
  production workflows requiring photo uploads.
- Offline Feed browsing, local draft creation, draft
  persistence and recovery are supported. Automatic
  offline submission, background report synchronization
  and offline claim synchronization are not implemented.
- Android integration tests verify database reopening
  and application reinitialization, not full Android
  process-death recovery.
- Campus location lookups are restricted to three
  supported AAU campuses.
- Current claim identifiers and approval rules enforce
  duplicate-claim restrictions and a single approved
  claim per item. Historical claims with legacy identifiers
  retain the migration limitation described in
  [docs/F-M4_MIGRATION.md](docs/F-M4_MIGRATION.md).
- Account deletion and automated remote data retention
  mechanisms are not implemented.
- Automatic cleanup of all possible orphaned production
  photo uploads is not implemented.
- Known usability findings and unresolved issues are
  documented in [USER_TEST.md](USER_TEST.md).
- Physical-device verification, production backend workflow
  verification, final-tag CI and release publication remain
  outstanding. The integrated signed APK passed the Android
  emulator installation and startup smoke check.

The final release evidence and deployment limitations
are maintained in [RELEASE.md](RELEASE.md).
