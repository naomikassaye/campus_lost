# Release checklist

- **Application:** CampusLost
- **Milestone:** Final submission (in progress)
- **Last updated:** 26 December 2026

Checked boxes represent items verified during current development. Unchecked boxes identify work requiring completion or further verification before final release.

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
- [ ] Confirm final version and build number before distribution.

## 2. Configuration and backend

- [x] Firebase initialization is configured for Android.
- [x] Firebase environment selection uses Android flavours, with FIREBASE_EMULATOR_HOST available for development.
- [x] Android emulator backend configuration supports host `10.0.2.2`, Authentication port `9099` and Firestore port `8081`.
- [x] Firestore security rules are implemented, with 58 passing local emulator security tests, including atomic approval and rollback tests, recorded in the README. Retest on the final integrated commit.
- [x] Nominatim lookups are restricted to three predefined public AAU campus IDs and initiated on user request.
- [x] Nominatim integration uses application-identifying request headers and OpenStreetMap attribution.
- [x] Configure, build and launch both Android flavours.
- [x] Both application IDs coexist on the Android emulator.
- [x] Development Authentication and Firestore verified against `demo-campuslost`.
- [x] Production debug startup verified against `campuslost-aau`.
- [x] Verified on Android that production rejects emulator host overrides and development rejects the obsolete emulator flag.
- [x] Verified Android startup logs identify `demo-campuslost` for development and `campuslost-aau` for production.
- [x] Environment resolution and validation are tested independently, and the environment provider requires an explicit override.
- [ ] Complete and verify local REST test server integration.
- [ ] Verify production networking on the signed release build.
- [x] Verified integrated Firebase Authentication and Firestore workflows using local emulators.
- [ ] Verify production Firebase Authentication and Firestore repository integration.
- [ ] Deploy and verify the approved Firestore security rules.
- [ ] Confirm that production builds do not connect to development emulators.
- [ ] Review network requests, error messages and debug logging in release builds.
- [ ] Verify that no passwords, service-account credentials, signing keys or other private secrets are tracked in the repository.
- [ ] Review Firebase access policies and Nominatim usage-policy compliance after final integration.
- [x] Reject obsolete emulator flags and production emulator host overrides before Firebase initialization.
- [x] Verify development and production REST repository wiring through automated tests without external network requests.
- [x] Configured Firebase Storage and the development Storage emulator on port 9199.
- [x] All four Storage security rules tests pass, including ownership, authenticated access, invalid uploads, overwrite prevention and deletion restrictions.
- [x] Verified camera and gallery photo uploads, Firestore reference persistence and authenticated retrieval on the Android emulator.
- [x] Verified failed upload recovery and retry without duplicate reports under tested conditions.
- [ ] Verify recovery after ambiguous Firestore writes and cross-restart submission retries.
- [ ] Confirm production Storage bucket access, authorized billing and security rules deployment.
- [ ] Implement and verify orphan cleanup and retention procedures.

## 3. Quality and accessibility

- [x] Accessibility widget tests cover Login, Feed and Report Item in light and dark themes.
- [x] Android and iOS touch-target guidelines are tested.
- [x] Semantic labels and text contrast are tested.
- [x] All 42 accessibility tests pass, including 200% text-scaling regression tests.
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
- [ ] Run `flutter analyze --fatal-infos` on the final integrated commit.
- [ ] Run `flutter test --coverage` and record the results in `MILESTONE.md`.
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
- [ ] Review the merged Android release manifest, including plugin-added permissions.
- [ ] Review camera and photo-picker permission behaviour on supported devices.
- [ ] Verify development-only cleartext configuration is not included in the production release manifest.
- [x] Updated the data-safety table after Firebase and local-storage integration.
- [ ] Review the retention policy and authorized account/data deletion mechanism.
- [ ] Confirm privacy disclosures match any features added before final submission.

## 5. Release build and signing

- [x] Android debug build has been successfully generated and installed.
- [ ] Configure a dedicated release signing key.
- [ ] Remove the temporary debug signing configuration from the release build type.
- [ ] Store signing credentials outside version control.
- [ ] Back up the release keystore securely and document authorized access.
- [ ] Review Firebase plugin Kotlin Gradle Plugin compatibility warnings before upgrading the Flutter toolchain.
- [ ] Build the signed production APK.
- [ ] Evaluate release obfuscation and retain debugging symbols if enabled.
- [ ] Record the final APK size.
- [ ] Install and test the signed release APK on a clean test device.

## 6. Distribution

Planned distribution: signed Android APK shared directly with testers and attached to the final GitHub release.

- [ ] Prepare the signed APK.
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
