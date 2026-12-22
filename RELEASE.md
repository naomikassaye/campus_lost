# Release checklist

- **Application:** CampusLost
- **Milestone:** 2 - First pass
- **Last updated:** 22 December 2026

Checked boxes represent items verified during current development. Unchecked boxes identify work requiring completion or further verification before final release.

## 1. Application identity

- [x] Android application ID and namespace are `et.edu.aau.campuslost`.
- [x] Application version is defined in `pubspec.yaml` as `1.0.0+1`.
- [x] Android version name and version code are obtained from Flutter configuration.
- [ ] Review the Android launcher label, currently `campus_lost`, and set the intended public-facing name.
- [ ] Verify the final launcher icon on an installed release build.
- [ ] Verify the launch screen and startup appearance.
- [ ] Confirm final version and build number before distribution.

## 2. Configuration and backend

- [x] Firebase initialization is configured for Android.
- [x] Firebase emulator configuration is controlled through `USE_FIREBASE_EMULATOR` and `FIREBASE_EMULATOR_HOST`.
- [x] Android emulator backend configuration supports host `10.0.2.2`, Authentication port `9099` and Firestore port `8081`.
- [x] Firestore security rules are implemented, with 56 passing local emulator security tests recorded in the README. Retest on the final integrated commit.
- [x] Nominatim lookups are restricted to three predefined public AAU campus IDs and initiated on user request.
- [x] Nominatim integration uses application-identifying request headers and OpenStreetMap attribution.
- [ ] Complete development and production build flavours.
- [ ] Verify production Firebase Authentication and Firestore repository integration.
- [ ] Deploy and verify the approved Firestore security rules.
- [ ] Confirm that production builds do not connect to development emulators.
- [ ] Review network requests, error messages and debug logging in release builds.
- [ ] Verify that no passwords, service-account credentials, signing keys or other private secrets are tracked in the repository.
- [ ] Review Firebase access policies and Nominatim usage-policy compliance after final integration.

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
- [ ] Verify data persistence across application restarts.
- [ ] Verify offline browsing and network-error recovery.
- [ ] Verify that clearing the local item cache preserves remote records and theme settings.
- [ ] Test camera and photo selection when permissions are refused.
- [ ] Run `flutter analyze --fatal-infos` on the final integrated commit.
- [ ] Run `flutter test --coverage` and record the results in `MILESTONE.md`.
- [ ] Verify the README setup instructions from a clean clone using the course toolchain.

## 4. Permissions and privacy

- [x] Android main manifest declares the Internet permission.
- [x] Android manifest contains an HTTPS intent query for opening external links.
- [x] First-pass `PRIVACY.md` includes the data-safety table, access control, local storage, retention and external-service disclosures.
- [x] Nominatim lookup requests do not use private free-text report locations.
- [x] Selected item photographs remain device-local in the current implementation.
- [ ] Review the merged Android release manifest, including plugin-added permissions.
- [ ] Review camera and photo-picker permission behaviour on supported devices.
- [ ] Verify debug-only cleartext configuration is not included in the release manifest.
- [ ] Update the data-safety table after final Firebase and local-storage integration.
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
- [ ] Tag the verified Milestone 2 submission commit as `m2`.
- [ ] Preserve the existing `m1` tag.
- [ ] Tag the verified final release commit as `final` when the final submission requirements are satisfied.

## 8. Milestone 2 — S3 verification evidence

Verified on 22 December 2026:

- Flutter formatting: 6 files checked; no changes required.
- Static analysis: no issues found.
- Flutter regression suite: 247 tests passed.
- Accessibility suite: 42 tests passed.
- Coverage summary tool: 6 tests passed.
- Lines found: 2,229.
- Lines hit: 1,737.
- Line coverage: 77.93%.
- Git whitespace check: passed.

These results apply to the S3 feature branch.
Final integrated verification will be performed before
the Milestone 2 submission tag.

This checklist describes the project as a whole, including
previously merged Milestone 2 pull requests.

The Android identity, manifest permissions, Firebase setup,
privacy disclosures and REST configuration were rechecked
against main at commit `c216ac0` on 22 December 2026.

All integration-dependent checks and test results must be
reverified on the final Milestone 2 submission commit.
