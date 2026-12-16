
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

At the Firebase bootstrap stage, Firestore uses temporary
deny-all security rules. Application-specific security rules
will be implemented and tested before enabling client access.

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
- 102 passing automated tests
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

During the Firebase bootstrap stage, this is expected
because Firestore uses temporary deny-all rules.

Do not disable security rules to bypass this error.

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

At the Firebase bootstrap stage:

- Firebase is configured for Android only.
- Real Firebase repository integration is still in progress.
- Local persistence and REST integration are being developed.
- Firestore client access remains restricted by deny-all rules.
- Development and production build flavors are not yet implemented.
- Cloud photo uploads are not supported.
- Physical Android device connectivity has not been verified.

These sections will be updated as the remaining Milestone 2
implementations are merged.
