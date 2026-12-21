
# CampusLost

Campus lost and found application for university students

CampusLost helps university students report lost and found items,
browse item reports, submit claims, and coordinate item recovery
with campus custodians.

## Project Status

Milestone 2 — Persistence and Remote Data Integration

The application is built using Flutter and follows a feature-based
architecture with repository interfaces separating presentation,
domain, and data layers.
The shared foundation and Firebase bootstrap are complete.
Application-specific Firestore security rules have been implemented
and verified locally with 56 passing emulator security tests.

The campus map REST integration is implemented and verified
on Android. Theme preference persistence has also been implemented.

Firebase repository integration and offline item cache integration
remain in progress. Production deployment of the application-specific
Firestore rules remains pending.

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

```bash
flutter run -d <device-id>
```

For example:

```bash
flutter run -d emulator-5554
```

Firebase is currently configured for Android. Other platforms
retain the mock-backed development workflow at this stage.

## Firebase Configuration

The project uses the Firebase Spark (free) plan.

| Setting | Value |
| --- | --- |
| Firebase project | CampusLost |
| Project ID | campuslost-aau |
| Authentication | Email/password |
| Database | Cloud Firestore |
| Database location | africa-south1 |
| Android application ID | et.edu.aau.campuslost |
| Development application ID | et.edu.aau.campuslost.dev |

The development Android application is registered in Firebase.
Android build flavors will be configured in the final milestone.

The following configuration files are included in the repository:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `.firebaserc`
- `firebase.json`
- `firestore.rules`

A clean clone does not require running `flutterfire configure`
again for the existing Android application.

Do not replace these configuration files without coordinating
with the team.

Firebase client configuration files are not service account
credentials. Never commit service account private keys,
passwords, or other sensitive credentials.

## Local Firebase Development

The Firebase Emulator Suite allows developers to work with
Authentication and Firestore without modifying cloud data.

### 1. Install Firebase CLI

```bash
npm install -g firebase-tools
```

Verify the installation:

```bash
firebase --version
java -version
```

### 2. Start the Firebase emulators

From the project root, run:

```bash
firebase emulators:start --only auth,firestore --project campuslost-aau
```

Keep this terminal running while developing.

The emulator configuration is already included in `firebase.json`.

| Service | Host port |
| --- | --- |
| Firebase Authentication | 9099 |
| Cloud Firestore | 8081 |
| Emulator Suite UI | 4000 |

Open the Emulator Suite UI:

http://127.0.0.1:4000

### 3. Run CampusLost in emulator mode

Open a second terminal in the project root.

Ensure that the Android emulator is running:

```bash
flutter devices
```

Run the application:

```bash
flutter run -d emulator-5554 --dart-define=USE_FIREBASE_EMULATOR=true
```

Replace `emulator-5554` with the actual Android device ID
if necessary.

The Android emulator uses `10.0.2.2` to access services
running on the development computer.

Firebase emulator connections are configured before the
Flutter application starts.

Cleartext HTTP is permitted only in Android debug builds
to support local Firebase emulator communication.

### Physical Android Devices

The emulator host can be overridden:

```bash
flutter run -d <device-id> --dart-define=USE_FIREBASE_EMULATOR=true --dart-define=FIREBASE_EMULATOR_HOST=<host-ip>
```

Physical-device access requires additional emulator network
binding and firewall configuration. The computer and device
must be able to communicate securely.

Physical-device emulator connectivity has not yet been verified.
The Android virtual device is the currently tested environment.

Do not expose Firebase emulator ports to public networks.

## Test Accounts

The following synthetic accounts are used for development:

| Email | Role |
| --- | --- |
| student@aau.edu.et | Student |
| custodian@aau.edu.et | Custodian |

Cloud Firebase test account passwords are shared privately
with authorized team members and are not stored in this
repository.

Cloud accounts are separate from local emulator accounts.
They are not automatically copied into the Emulator Suite.

At the Firebase bootstrap stage, the application still uses
the existing in-memory authentication repository.

The M1 mock authentication accounts remain available for
testing until the Firebase repository integration is complete.

## REST Integration

CampusLost uses OpenStreetMap Nominatim to provide approximate
campus locations on the Item Details screen, supporting user
story 5.

The integration uses Dio for HTTP requests, a DTO for response
parsing and mapping, and the `PlaceRepository` interface to
separate the presentation layer from the external service.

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

The public Nominatim usage policy limits aggregate application
traffic to one request per second. Before wider deployment,
application-wide rate limiting and the ability to switch
service providers without an application update must be addressed.

Usage policy:
https://operations.osmfoundation.org/policies/nominatim/

### Verification

The REST integration is covered by repository tests, widget
tests and an item details retry flow test.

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

Custodian privileges are assigned by an authorized administrator.
Ordinary users must not be able to grant themselves
custodian privileges.


### Item reports

Document path: `items/{itemId}`

| Field | Type |
| --- | --- |
| type | string: lost or found |
| title | string |
| description | string |
| category | string: keys, ids, calculators or chargers |
| location | string |
| handoverPoint | optional string or null |
| imageUrl | optional string or null |
| reporterId | string: Firebase Authentication UID |
| createdAt | timestamp |
| status | string: open, held, claimed or returned |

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

Item and claim document IDs are intended to supply the
corresponding domain model IDs. Enum values are stored by name.

### Firestore Security Rules

Application-specific authorization rules are defined in
`firestore.rules`.

The rules enforce:

- Ownership of user profiles.
- Student-only client registration.
- Prevention of client-side role changes.
- Authenticated item report reads.
- Ownership of newly created reports.
- Claimant-only or custodian access to claim documents.
- Custodian-only item and claim status changes.
- Required document fields, field types and status values.
- Prevention of unauthorized field modifications.
- Default denial for unauthorized collections and operations.

Students must query claims using their own claimant ID.
Custodians may retrieve all claims.

The rules have passed 56 local emulator security tests.
Production deployment remains pending review.


## Project Structure

```text
lib/
├── app.dart
├── main.dart
├── firebase_options.dart
├── core/
│   ├── errors/
│   ├── router/
│   └── widgets/
└── features/
    ├── auth/
    ├── feed/
    ├── item_details/
    └── profile/

test/
├── core/
└── features/

android/
firebase.json
firestore.rules
```

This is a simplified overview of the shared foundation
and Firebase bootstrap structure.

Feature modules separate domain contracts, data
implementations, and presentation logic where applicable.

## Testing and Code Quality

Install dependencies before running the following checks.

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

Verified on 19 December 2026:

| Test category | Passed |
| --- | ---: |
| User profile security | 8 |
| Item report security | 17 |
| Claim security and workflow | 22 |
| Unauthenticated access and default denial | 9 |
| Total | 56 |

- Failed tests: 0
- Skipped tests: 0
- Test duration: approximately 9.1 seconds
- Exit code: 0

Permission-denied messages are expected during negative tests.
These tests deliberately attempt operations that security
rules must reject.

The test results verify the implemented local authorization
rules. They do not establish production deployment or
complete backend integration.

The claim approval workflow currently involves multiple
operations. Atomic updates and concurrent approval handling
remain an integration consideration.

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

Ensure the application is running in debug mode with
`USE_FIREBASE_EMULATOR=true`.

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
- Firebase emulator HTTP access is restricted to debug builds.
- Service account private keys must not be committed.
- Cloud photo storage is outside the current milestone scope.
- Report photos remain local to the device.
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
- Preserve the `m1` milestone tag.
- Commit required generated source files.
- Document significant technical decisions and AI assistance.

## Current Limitations

At the current Milestone 2 development stage:

- Firebase is configured for Android only.
- Real Firebase repository integration is still in progress.
- Offline item cache integration is still in progress.
- Campus map lookups are limited to three supported AAU campuses.
- Application-specific Firestore rules are verified locally,
  but production deployment remains pending review.
- Multi-document claim approval and concurrent approval
  consistency require further integration verification.
- Account deletion and automatic remote data retention
  mechanisms are not yet implemented.
- Development and production build flavors are not yet implemented.
- Cloud photo uploads are not supported.
- Physical Android device connectivity has not been verified.

These sections will be updated as the remaining Milestone 2
implementations are merged.
