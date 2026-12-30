# Release checklist

- **Application:** CampusLost
- **Milestone:** Final submission (in progress)
- **Last updated:** 30 December 2026

Checked boxes represent verified items. Unchecked boxes identify work requiring completion or further verification. Section 11 records the latest integrated coursework release evidence; earlier sections preserve historical results.

## 1. Application identity

- [x] Production application ID and namespace are et.edu.aau.campuslost; development application ID is et.edu.aau.campuslost.dev.
- [x] Application version is defined in `pubspec.yaml` as `1.0.0+1`.
- [x] Android version name and version code are obtained from Flutter configuration.
- [x] Configured launcher names as CampusLost Dev and CampusLost.
- [x] Original CampusLost branding assets generated and visually verified.
- [x] All five Android launcher icon densities corrected and integrated.
- [x] Android 8+ adaptive launcher icon integrated and verified on both debug flavours.
- [x] Native splash resources configured for Android before API 31 and API 31+.
- [x] Development and production launcher icons verified on debug APKs.
- [x] Native splash verified in light and dark modes on the Android 17 emulator.
- [ ] Verify branding on older supported Android versions.
- [ ] Verify the final launcher icon on an installed release build.
- [ ] Verify the launch screen and startup appearance.
- [x] Confirm production APK version 1.0.0, version code 1 (Section 11).

## 2. Configuration and backend

- [x] Firebase initialization is configured for Android.
- [x] Firebase environment selection uses Android flavours, with FIREBASE_EMULATOR_HOST available for development.
- [x] Android emulator backend configuration supports host `10.0.2.2`, Authentication port `9099` and Firestore port `8081`.
- [x] Firestore security rules are implemented and tested locally. Integrated local emulator verification recorded 111 passing Firestore rules tests at revision `654d68b` (Section 11).
- [x] Nominatim lookups are restricted to three predefined public AAU campus IDs and initiated on user request.
- [x] Nominatim integration uses application-identifying request headers and OpenStreetMap attribution.
- [x] Configure, build and launch both Android flavours.
- [x] Both application IDs coexist on the Android emulator.
- [x] Development Authentication and Firestore verified against `demo-campuslost`.
- [x] Production debug startup verified against `campuslost-aau`.
- [x] Verified on Android that production rejects emulator host overrides and development rejects the obsolete emulator flag.
- [x] Verified Android startup logs identify `demo-campuslost` for development and `campuslost-aau` for production.
- [x] Environment resolution and validation are tested independently, and the environment provider requires an explicit override.
- [x] Verified local REST server integration through the
  Flutter smoke test and Story 5 Android integration test.
  The standalone Node.js server suite also passed all
  17 tests on 30 December 2026 at revision `843d063`.
- [ ] Verify production networking on the signed release build.
- [x] Verified integrated Firebase Authentication and Firestore workflows using local emulators.
- [ ] Verify production Firebase Authentication and Firestore repository integration.
- [ ] Deploy and verify the approved Firestore security rules.
- [ ] Confirm that production builds do not connect to development emulators.
- [ ] Review network requests, error messages and debug logging in release builds.
- [x] Performed targeted tracked-file credential checks
  at revision `843d063` on 30 December 2026. No matching
  sensitive filenames, private-key indicators or Firebase
  service-account credential indicators were found.
  This is not a comprehensive secret-scanning audit;
  repeat the checks against the final merged revision.
- [ ] Review Firebase access policies and Nominatim usage-policy compliance after final integration.
- [x] Reject obsolete emulator flags and production emulator host overrides before Firebase initialization.
- [x] Verify development and production REST repository wiring through automated tests without external network requests.
- [x] Configured Firebase Storage and the development Storage emulator on port 9199.
- [x] All six Storage security rules tests pass in the integrated local emulator run (Section 11). Earlier tests included ownership, authenticated access, invalid uploads, overwrite prevention and deletion restrictions.
- [x] Verified camera and gallery photo uploads, Firestore reference persistence and authenticated retrieval on the Android emulator.
- [x] Verified failed upload recovery and retry without duplicate reports under tested conditions.
- [ ] Verify recovery after ambiguous Firestore writes and cross-restart submission retries.
- [ ] Confirm production Storage bucket access, authorized billing and security rules deployment.
- [ ] Implement and verify orphan cleanup and retention procedures.

## 3. Quality and accessibility

- [x] Accessibility widget tests cover Login, Feed and Report Item in light and dark themes.
- [x] Android and iOS touch-target guidelines are tested.
- [x] Semantic labels and text contrast are tested.
- [x] Original 42-test accessibility suite passed at 360dp and 900dp on revision `2f56f72`, including enlarged text scaling.
- [x] The 160 extended scenarios in `test/accessibility/extended_screen_accessibility_test.dart` passed at `2f56f72` (see AI_USAGE.md and ACCESSIBILITY.md).
- [x] Integrated Flutter regression suite includes `test/accessibility/receipts_and_campus_accessibility_test.dart` and `test/features/auth/email_verification_test.dart` (743 total tests at `654d68b`; individual counts not asserted).
- [x] Manual large-text checks have been performed on the Android 17 emulator.
- [x] First-pass accessibility findings are documented in `ACCESSIBILITY.md`.
- [x] Coverage summary tool and its six tests are implemented.
- [x] Android debug APK successfully built, installed and launched.
- [ ] Complete accessibility checks for the remaining screens.
- [ ] Verify both themes on the final integrated application.
- [ ] Review all user-facing English messages and confirm any additional supported languages before release.
- [x] Verified session restoration, theme persistence and item availability after an Android hot restart.
- [x] Verified offline browsing and network-error recovery under tested Android emulator conditions.
- [x] Verified that clearing the local item cache preserves remote records and theme settings.
- [ ] Test camera and photo selection when permissions are refused.
- [x] Run `flutter analyze --fatal-infos` on integrated revision `654d68b`: no issues found.
- [x] Run `flutter test --coverage` on integrated revision `654d68b`: 743 tests passed; 77.90% line coverage. See Section 11.
- [x] Verified README setup from a clean clone at d5d7804; repeat final automated verification on merged main.
- [x] F-N3 static analysis completed with no issues.
- [x] F-N3 regression suite after review fixes: 349 passing Flutter tests with 79.04% line coverage.
- [x] Verified camera capture, gallery selection, image replacement, cancellation and removal on the Android emulator.
- [x] Verified found-item photo validation and lost-item submission without a photo.
- [ ] Verify explicit upload cancellation and physical-device permission outcomes.

## 4. Permissions and privacy

- [x] Android main manifest declares the Internet permission.
- [x] Android manifest contains an HTTPS intent query for opening external links.
- [x] First-pass `PRIVACY.md` includes the data-safety table, access control, local storage, retention and external-service disclosures.
- [x] Nominatim lookup requests do not use private free-text report locations.
- [x] Verified selected photos remain local until submission under tested development conditions.
- [x] Verified authorized image retrieval and anonymous access denial through Storage emulator tests.
- [ ] Verify production Storage access controls after deployment.
- [x] Reviewed the merged Android production release manifest and plugin-added permissions on 29 December (Section 10). Repeat inspection of the final packaged APK.
- [ ] Review camera and photo-picker permission behaviour on supported devices.
- [x] Earlier merged production manifest inspection confirmed cleartext disabled and development network configuration absent (Section 10). Final packaged manifest inspection remains outstanding.
- [x] Updated the data-safety table after Firebase and local-storage integration.
- [ ] Review the retention policy and authorized account/data deletion mechanism.
- [x] Updated PRIVACY.md with final-milestone data handling, local emulator security test counts and on-device AI disclosure aligned with AI_FEATURE.md. Final packaged-build privacy verification remains outstanding.

## 5. Release build and signing

- [x] Android debug build has been successfully generated and installed.
- [x] Configure a dedicated release signing key.
- [x] Use the dedicated release key for production release; development release uses debug signing.
- [x] Store signing credentials outside version control.
- [x] Build, sign, install and launch the initial production APK.
- [x] Verify the initial APK's release signature and SHA-256 checksum.
- [x] Verify signing configuration presence and keystore-file validation; the successful signed build separately verifies credential usability.
- [x] Verify missing signing credentials are explicitly rejected.
- [ ] Back up the release keystore securely and document authorized access.
- [ ] Review Firebase plugin Kotlin Gradle Plugin compatibility warnings before upgrading the Flutter toolchain.
- [x] Rebuild the signed production APK from integrated revision `654d68b`.
- [ ] Evaluate release obfuscation and retain debugging symbols if enabled.
- [x] Record the integrated production APK size: 94.8 MB (Flutter build output).
- [x] Install and launch the integrated signed APK on the Android emulator.
- [ ] Verify installation on a clean physical test device.

## 6. Distribution

Planned distribution: signed Android APK shared directly with testers and attached to the final GitHub release.

- [x] Prepare the signed APK and preserve a checksum-verified copy.
- [ ] Provide installation instructions for Android testers.
- [ ] Verify installation and update behaviour.
- [ ] Verify the complete lost-and-found and claim workflows on the distributed build.
- [ ] Attach the verified APK to the final GitHub release.

## 7. After release

- [ ] Collect tester feedback and record reported defects.
- [ ] Establish a process for investigating crashes and application errors without collecting unnecessary personal information.
- [ ] Update `README.md`, `PRIVACY.md`, `ACCESSIBILITY.md` and `MILESTONE.md` to match the distributed application.
- [ ] Update `AI_USAGE.md` with verified AI-assisted changes.
- [x] Preserve the existing `m2` tag.
- [x] Preserve the existing `m1` tag.
- [ ] Tag the verified final release commit as `final` when the final submission requirements are satisfied.

## 8. Milestone 2 - Clean-clone verification evidence

Verified on 22 December 2026:

| Verification | Result |
| --- | --- |
| Flutter version | 3.47.7 |
| Dart version | 3.13.5 |
| Static analysis | No issues found |
| Flutter regression suite | 279 tests passed |
| Accessibility suite | 42 tests passed |
| Coverage summary tool | 6 tests passed |
| Firestore security rules | 58 tests passed |
| Lines found | 2,364 |
| Lines hit | 1,849 |
| Line coverage | 78.21% |

The accessibility and coverage-tool tests are included in
the Flutter regression suite.

The Firestore rules tests are a separate emulator-based suite.
They include two atomic approval and rollback regression tests.

### Manual integrated verification

The Android Studio Medium Phone emulator running Android 17
(API 37) was used with the local Firebase Emulator Suite.

- [x] Student registration and authentication.
- [x] Firestore user profile creation.
- [x] Item reporting, Feed display and item details.
- [x] Campus map lookup.
- [x] Student claim submission and duplicate claim prevention.
- [x] Custodian approval and item status synchronization.
- [x] Item return workflow.
- [x] Session restoration and theme persistence.
- [x] Offline browsing under tested emulator conditions.
- [x] Local cache clearing and network recovery.
- [x] Preservation of remote records and theme settings.

### Verification scope

The earlier S3 branch recorded 247 Flutter tests and 77.93%
line coverage. The integrated N4 results above supersede those
branch-specific figures.

The Android identity, manifest permissions, Firebase setup,
privacy disclosures and REST configuration were previously
rechecked against main at commit c216ac0.

The original integrated verification was performed on the N4
branch based on main commit f0d0be2, with 78.17% coverage.
The clean-clone results above were obtained at d5d7804,
with 78.21% coverage.

Clean-clone setup was verified at d5d7804. Subsequent changes
before the Milestone 2 tag were documentation only. The automated checks must
be repeated on the final merged commit before tagging.

Production deployment, signing, distribution and outstanding
release checks are not established by these development tests.

## 9. F-N3 - Camera and Firebase Storage verification

### Initial implementation verification — 26 December 2026

The following results were recorded before the F-N3 review fixes.
Updated regression results are provided below.

| Verification | Result |
| --- | --- |
| Static analysis | No issues found |
| Flutter regression suite | 340 tests passed |
| Accessibility suite | 42 tests passed |
| Firestore security rules | 58 tests passed |
| Storage security rules | 4 tests passed |
| Lines found | 2,658 |
| Lines hit | 2,087 |
| Line coverage | 78.52% |

The accessibility tests are included in the Flutter regression suite.
The Firestore and Storage rules suites are separate.

### Manual Android emulator verification

- [x] Camera capture and image preview.
- [x] Gallery image selection.
- [x] Image replacement, cancellation and removal.
- [x] Found-item photo validation.
- [x] Actual Firebase Storage upload.
- [x] Storage object reference saved in Firestore using imageUrl.
- [x] Uploaded image displayed in Feed and Item Details.
- [x] Image retrieval after application restart.
- [x] Image retrieval by another authenticated student.
- [x] Failed upload preserves the report form and selected photo.
- [x] Successful retry after connectivity is restored.
- [x] Lost-item submission without a photo.
- [x] Submission and retry business logic managed by a Riverpod notifier.
- [x] Distinct camera and gallery permission outcomes covered by unit tests.
- [x] Camera and gallery cancellation messages verified on Android.
- [x] Account-scoped Android lost-photo recovery implemented and tested.
- [x] Photo recovery verified during Android activity recreation.
- [x] Photo selection, replacement, removal and submission verified.
- [ ] Verify photo recovery after complete Android process termination.
- [ ] Verify permission outcomes on a physical Android device.

### F-N3 review verification — 26 December 2026

| Verification | Result |
|---|---|
| Static analysis | No issues |
| Report Item tests | 43 passed |
| Flutter regression suite | 349 passed |
| Line coverage | 79.04% (2150/2720) |
| Formatting | Passed |
| Manual Android emulator verification | Passed |

### Verification scope and limitations

Testing was performed on the Android 17 (API 37) emulator
using the isolated demo-campuslost Firebase project.

Production Storage access, physical-device permission testing,
complete Android process-death recovery, automatic orphan cleanup,
explicit upload cancellation and cross-restart retry verification
remain outstanding. Firestore enforcement of photo references and
found-item photo requirements is deferred to F-N4.

Repeat automated verification on the final integrated commit.

## 10. F-N4 — Initial signed production release verification

This section preserves initial and pre-integration evidence. Section 11 records the subsequent integrated verification and current outstanding requirements.

- **Date:** 28 December 2026
- **Owner:** Naomi Kassaye Tuffa
- **Signing configuration revision:** `49db33d`
- **Status:** Initial signed release candidate verified;
  final integration and production backend verification pending.

### Signing and installation evidence

| Verification | Result |
| --- | --- |
| Application ID | et.edu.aau.campuslost |
| Version | 1.0.0+1 |
| APK size | 99,289,123 bytes |
| Release signing key | Dedicated RSA 2048-bit key |
| APK signature verification | Passed, APK Signature Scheme v2 |
| Installation | Passed |
| Production startup | MainActivity running |
| Development and production coexistence | Passed |
| Tracked signing credentials | None found |

The production release APK was initially rejected as an update
to the previously installed debug-signed production application
because its signing certificate differed.

Only the old production application was uninstalled. The signed
release APK then installed successfully. The development flavour
remained installed separately.

### Signing configuration

The release keystore and its properties file are stored outside
the Git repository, in a private signing directory under the
developer's home directory.

The Android production release build uses the dedicated
release signing configuration rather than the debug signing key.

Repository-wide ignore rules protect key.properties, .jks
and .keystore files from accidental commits. No signing
credentials were found in the tracked-file check.

Private signing credentials are not included in this report.
Secure backup of the keystore must be confirmed before final
distribution.

To reproduce a signed release build, an authorized release
maintainer must provide a private signing configuration at:

`~/.campuslost-signing/key.properties`

The file must define storeFile, storePassword, keyAlias and
keyPassword. Its values and the keystore must not be committed.

Build command:

flutter build apk --release --flavor production

The release build must use the authorized CampusLost signing
key. A debug key must not substitute for the release key.

The `verifyProductionReleaseSigning` Gradle task checks
that the following required signing properties are non-empty:

- `storeFile`
- `storePassword`
- `keyAlias`
- `keyPassword`

It also checks that the configured keystore file exists.

This is a configuration-presence and keystore-file check.
It does not independently verify the correctness of the
passwords, the existence of the configured key alias within
the keystore or the validity of the signing certificate.

Successful release signing is established separately
through an actual signed build and APK signature verification.

Verification on 28 December 2026 confirmed that:

- Validation succeeds with the release signing configuration.
- The validation task is included in the production release
  assembly task graph.
- Validation fails with a clear error when signing properties
  are unavailable.
- The missing-configuration test returned exit code 1.

The private signing configuration was restored after testing.

### Production signing task dependencies

On 30 December 2026, both production release Gradle
task graphs were inspected using `--dry-run`.

| Production build path | Signing validation dependency |
| --- | --- |
| `:app:assembleProductionRelease` | Confirmed |
| `:app:bundleProductionRelease` | Confirmed |

Both task graphs included
`:app:verifyProductionReleaseSigning`.

The dry-run checks establish task dependency inclusion.
They do not execute the validation task or produce signed
release artifacts.

The APK remains the intended coursework distribution
artifact. An App Bundle task graph was also checked,
but a signed App Bundle was not generated or verified
as part of this additional check.

The initial signed APK build provides separate evidence
that the configured signing credentials worked at the
time of that build.

### Signing configuration separation

Following peer review on 30 December 2026, signing
configuration was separated by application flavour.

The Gradle signing report confirmed the following:

| Build variant | Signing configuration |
| --- | --- |
| developmentDebug | Debug |
| developmentRelease | Debug |
| productionDebug | Debug |
| productionRelease | Dedicated release key |

Development release builds are intended for testing and
do not require the production signing key.

The production signing validation task was also restricted
to production-specific signing and packaging tasks.

Gradle dry-run verification confirmed that the production
APK and App Bundle task graphs include the validation
task, while the development release APK task graph does not.

These checks verify signing configuration assignments
and task dependencies. The final signed production APK
must still be built and its signature verified after
integration.

### Initial APK checksum

SHA-256:

93E1C395A6F23EAD0EDAE6C3ED7E76933CA7010395BAB2C8ED3F803766A76D14

This checksum applies only to the initial signed release
candidate. The final integrated APK will receive its own
checksum after rebuilding.

### Production backend readiness

- Firebase project `campuslost-aau` is accessible.
- Email/Password authentication is enabled.
- The default Cloud Firestore database exists.
- Existing user profile documents are present.
- The deployed Firestore rules currently deny client reads
  and writes.
- The Firebase project is on the Spark pricing plan.
- Production Cloud Storage verification remains pending
  because the required billing configuration has not been
  authorized.

The final Firestore rules will be deployed only after the
relevant pull requests have been reviewed and integrated.

### Storage security rules verification

On 28 December 2026, the Storage security rules were tested
using the isolated demo-campuslost Firebase emulator.

- Tests passed: 4
- Tests failed: 0
- Tests skipped: 0

Verification covered authenticated photo access, upload
ownership, path validation, content type, file size,
overwrite prevention, listing restrictions and owner-only
deletion.

Local Storage security verification passed. Production
Storage access remains unverified because billing
configuration has not been authorized.

### Item category compatibility

PR #44 introduces the Other item category.

Earlier application builds do not recognize the `other`
category value. Encountering a report with this category
may cause the Feed to display an unknown-category error.

Testers should update to the latest application build before
using the updated backend.

The updated Firestore security rules must be deployed as
part of the production release to permit Other-category
reports.

### Firestore photo-reference enforcement

On 29 December 2026, Firestore security rules were strengthened
to validate photo references when creating item reports.

The rules enforce the following requirements:

- New Found reports require a valid photo reference.
- Lost reports may be submitted without a photo.
- Supplied photo references must follow the application's
  Storage path format.
- Photo references must belong to the authenticated reporter.
- Empty, malformed, external and other-user photo references
  are rejected.
- Existing legitimate custodian status transitions remain
  supported for legacy reports without photos.

Ten additional regression tests were introduced, and the
existing test fixtures were updated.

| Verification | Result |
| --- | --- |
| Firestore security rules tests | 86 passed |
| Failed tests | 0 |
| Skipped tests | 0 |
| Existing claim workflows | Passed |
| Existing linked-report workflows | Passed |
| Legacy report status transition | Passed |

Verification was performed using the isolated
`demo-campuslost` Firestore emulator.

These rules validate photo-reference structure and ownership.
They do not establish that the referenced Storage object
exists.

Production deployment and verification on the final integrated
revision remain pending.

### Photo-reference compatibility and additional regression tests

The additional Firestore regression tests verified on
30 December 2026 were committed at revision `ec044eb`.

On 30 December 2026, the application photo-reference
generation was inspected against the Firestore create rule.

The `FirebaseReportPhotoRepository.upload` implementation
constructs photo references using the following expression:

`item-photos/$ownerId/${newReportIdentifier()}`

The `newReportIdentifier()` function generates 16 random
bytes using `Random.secure()`. Each byte is converted into
two lowercase hexadecimal characters, producing an
identifier of exactly 32 characters.

The application's `isReportPhotoPath()` function validates
the same path structure required by the Firestore rule:

`item-photos/{uid}/{32 lowercase hexadecimal characters}`

The Firestore rule additionally requires the owner segment
to match the authenticated reporter's UID.

Source inspection confirmed that the generated reference
format is compatible with the new Firestore validation.

Three additional Firestore regression tests were introduced
following peer review.

| Additional regression case | Result |
| --- | --- |
| Photo reference with extra path segments | Denied |
| Uppercase hexadecimal photo identifier | Denied |
| Photo-reference modification during custodian status update | Denied |
| Legitimate status-only update in the same regression test | Accepted |

The complete Firestore security rules suite was rerun
using the isolated `demo-campuslost` emulator.

| Verification | Result |
| --- | --- |
| Date | 30 December 2026 |
| Firestore tests passed | 89 |
| Failed | 0 |
| Skipped | 0 |
| Command exit code | 0 |

These results extend the earlier 86-test pre-integration
baseline. No application photo repository or Firestore
rule changes were required for these additional tests.

Source inspection establishes reference-format compatibility.
The security tests exercise synthetic references and do
not independently establish that a referenced Storage
object exists or that production Storage uploads succeed.

Final integrated verification and production deployment
remain pending.

### Pre-final-integration regression verification

Verification performed on 29 December 2026 at revision
`213c50c`.

| Verification | Result |
| --- | --- |
| Flutter static analysis | No issues found |
| Flutter regression suite | 685 passed |
| Lines found | 3,772 |
| Lines hit | 2,893 |
| Line coverage | 76.70% |
| Firestore security rules tests | 86 passed |
| Storage security rules tests | 4 passed |
| Flutter CI | Passed |
| Firestore CI | Passed |
| Story 4 Android device integration test | Passed |
| Overall CI | 3 of 3 checks passed |

The Storage and Firestore security tests were executed
against the isolated demo-campuslost emulator environment.

The Story 4 device integration test confirms that the
linked Found-report workflow remains functional with
the new photo-reference requirements.

These results establish a pre-final-integration baseline.
Final verification must be repeated after the remaining
functional pull requests are integrated.

### Production Android manifest verification

On 29 December 2026, the production release merged Android
manifest was generated successfully and inspected.

| Verification | Result |
| --- | --- |
| Production application ID | et.edu.aau.campuslost |
| Version name | 1.0.0 |
| Version code | 1 |
| Minimum Android SDK | 24 |
| Target Android SDK | 36 |
| Production cleartext traffic | Disabled |
| Development network security configuration | Not included |
| Explicit debuggable flag | Not present |
| Broad media/storage permissions | Not declared |
| Image Picker FileProvider | Not exported |
| Plugin-added components and permissions | Reviewed |

The development flavour retains its separate cleartext
networking configuration for emulator connectivity.

The production flavour explicitly disables cleartext traffic.

No unexpected application-defined exported components
were identified during the manifest inspection.

Gradle and Kotlin dependency deprecation warnings were
observed but did not prevent successful manifest generation.

Final packaged APK verification and production workflow
testing remain pending.

### Production billing and distribution decision

The CampusLost Firebase project remains on the Spark plan.

The team has not authorized a paid billing configuration.
Production Cloud Storage access is therefore unavailable.

Photo uploads, retrieval and Storage authorization have
been verified using the Firebase Storage emulator.

Production Found-report submission requiring photo uploads
remains limited by the absence of production Storage access.

The signed Android APK is intended as a coursework release
candidate. Full production photo workflow verification
remains outstanding.

No application security requirements have been relaxed to
work around the billing limitation.

### Remaining verification at the pre-integration stage

See Section 11 for the current status.

- Complete final integration and regression testing.
- Deploy and verify the approved production rules.
- Verify authorized production authentication and application
  workflows.
- Verify Storage if the appropriate billing configuration is
  authorized.
- Confirm secure keystore backups.
- Rebuild, install and verify the final signed APK.
- Publish the final APK and its SHA-256 checksum with the
  final Git release.

## 11. Final milestone integrated release verification

### Independent regression verification — 30 December 2026

**Verifier:** Naomi Kassaye Tuffa

**Tested revision:** `654d68b3bf6ff6d31d152ded442e00744ba69c87`

Verification was performed in a separate repository clone
after the final feature pull requests were merged.

| Verification | Result |
| --- | --- |
| Flutter static analysis | No issues found |
| Flutter automated tests | 743 passed, 0 failed |
| Line coverage | 77.90% (3,133 of 4,022 lines) |
| Firestore security rules tests | 111 passed, 0 failed |
| Storage security rules tests | 6 passed, 0 failed |
| Android integration tests | 7 passed, 0 failed |
| Integrated user story coverage | Stories 1–8 |

All Firebase security and Android integration tests used
the isolated development emulator environment.

The Android integration command completed with exit code 0.
An ADB uninstall failure occurred during the run, which
continued to completion. A Drift multiple database instance warning and a SQLite
cache-clearing failure were observed during Story 4.

These did not cause the integration test to fail, but
require follow-up investigation.

### Integrated production APK build

The first integrated production release build failed
during Java compilation because the generated Android
plugin registrant referenced the integration test plugin.
Stale generated plugin registration was suspected.

A clean rebuild using `flutter build apk --flavor production
--release` with dependency resolution enabled completed
successfully without application source-code changes.

| Property | Result |
| --- | --- |
| Tested source revision | `654d68b3bf6ff6d31d152ded442e00744ba69c87` |
| Build flavour | Production release |
| Application ID | `et.edu.aau.campuslost` |
| Application label | CampusLost |
| Version | 1.0.0 (version code 1) |
| APK size | 94.8 MB (Flutter build output) |
| Signature verification | Passed (APK Signature Scheme v2) |
| Signing key | RSA, 2048-bit; one signer |
| Android emulator installation | Successful |
| Startup smoke check | Successful; expected app screen visually confirmed |
| Preserved APK filename | `CampusLost-1.0.0-production-release.apk` |
| Preserved APK checksum | Matches the built APK |

APK SHA-256:

`EC7503FC0D9CB75D51A930E9C2126B6E09187719B0F3FF1B07FFCF1423431056`

Signing certificate SHA-256:

`80834fd0ab5967499212b4d5c8a5cbaf093d71656ecd0976f02372b8526d392d`

This confirms the integrated production APK builds, is
signed, installs and launches on the tested emulator.
It does not establish end-to-end production backend
availability or physical-device compatibility.

### Remaining submission and production requirements

Before publishing the coursework release:

- Reverify the exact merged main submission revision and
  rebuild and verify its signed production APK, including
  the packaged manifest and tracked-file credential review,
  before creating the final tag.
- Verify CI on the final submission revision and `final` tag.
- Confirm secure signing-key backup and authorized access.
- Attach the verified production APK and its SHA-256 checksum
  to the final GitHub release.

Production service readiness remains separate:

- Confirm AAU email verification delivery.
- Deploy and verify the approved Firestore security rules.
- Provision and verify production Storage if billing is
  authorized; do not relax security rules to bypass this
  limitation.
- Verify production networking and end-to-end workflows.

Production Storage access remains unavailable under the
selected Spark billing configuration, affecting workflows
requiring photo uploads. Successful emulator verification
and the signed APK startup check do not establish full
production service availability.
