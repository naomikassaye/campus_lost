# F-Me3 evidence (interim, 26 December 2026)

## Verified run

- Full suite: 388 tests passed (`flutter test --coverage`).
- Raw line coverage: 74.77% (2516 / 3365), generated files included.
- `main.dart` and `fake_place_repository.dart` are absent from the coverage data.
- `flutter analyze --fatal-infos`: clean on the last run shown (offline tests added).
- No `skip:`, `@Skip`, `solo:` or `markTestSkipped` found in `test/`.

## Repository and service inventory

"Gap" means no test was identified by reading test names and selected test code.

| Interface | Adapter | Success | Failure | Gap |
|---|---|---|---|---|
| AuthRepository | Firebase | Yes | Yes | Profile permission denied, sign-out failure |
| AuthRepository | InMemory | Yes | Yes | - |
| ItemRepository | Firestore | Yes | Yes | Failed add/update write, bad document on read |
| ItemRepository | InMemory | Yes | Yes | - |
| ItemRepository | Cached | Yes | Yes | - |
| ItemLocalDataSource | Drift | Yes | Yes | - |
| ItemLocalDataSource | InMemory | Yes | None | No natural failure path |
| ClaimRepository | Firestore | Yes | Yes | Failed add/approve commit, duplicate claim |
| ClaimRepository | InMemory | Yes | Yes | - |
| SettingsRepository | SharedPreferences | Yes | Yes | - |
| SettingsRepository | InMemory | Yes | None | No natural failure path |
| CacheMaintenance | Combined, SharedPreferences | Yes | Yes | - |
| CacheMaintenance | InMemory | Yes | None | No natural failure path |
| PlaceRepository | Nominatim (REST) | Yes | Yes | - |
| ReportPhotoRepository | Firebase | Yes | Yes | Direct download and delete success coverage not included |
| ReportPhotoRepository | InMemory | Yes | Yes | - |
| ReportDraftStorage | Drift | Yes | Yes | - |
| PendingSubmissionStore | SharedPreferences | Yes | Yes | Failed write |
| ReportDraftImageStorageService | File | Gap | Yes | Direct success test |
| ImagePickerService | Device | Yes | Yes | Unlisted plugin error not confirmed |
| ImageLabellingService | ML Kit | Yes | Yes | - |

## Screen states

| Screen | Loading | Data | Empty | Error |
|---|---|---|---|---|
| Feed | Yes | Yes | Yes | Yes |
| Item details | Yes | Yes | Yes (not found) | Yes |
| My activity | Yes | Yes | Yes | Yes |
| Review claims | Yes | Yes | Yes | Yes |
| Claim form | Yes | Yes | Yes (unavailable) | Yes |
| Place lookup | Yes | Yes | Yes | Yes |
| Login | Gap | Yes | n/a | Yes |
| Register | Gap | Gap (form toggle only) | n/a | Gap |
| Report Item | Gap | Yes | n/a | Yes |
| Report Item draft restore | Gap | Yes (provider test) | Gap | Yes (missing photo, provider test) |
| Profile/Settings | Gap | Yes | n/a | Gap |
| AI suggestion section | Yes | Yes | Yes | Yes |

The added rows are based on the auth form, report item screen, draft recovery,
profile screen and category suggestion section tests. "Gap" means none of those
files tests the state.

## Code observations for owners

- `FirebaseReportPhotoRepository.download` and `delete` do not convert Firebase errors to app exceptions.
- `FirestoreClaimRepository.add` does not check for duplicate claims.
- Offline with an unreadable cache, the cache error replaces the network error.
- Production code has several broad `catch (_)` blocks; they were not all reviewed individually.

## Still open

- Owner failure cases listed above.
- Section 19C integration audit; F-M2 and F-N5 review.
- Android, emulator and device testing.
- Regression sweep on merged `main`, both themes, 360 and 900 widths.
- Final re-run on the tagged commit and handover to Naomi.


## Update: 27 December 2026

Re-run after merging `feat/final-offline-drafts` (F-Me2 review fixes and latest main).

- `flutter analyze`: no issues.
- `flutter test --coverage`: 416 tests passed.
- Raw line coverage: 75.75% (2671/3526).
- `flutter build web`: succeeded (run before the final test-only change).
- Updated one test: cached items are now cleared even if clearing preferences fails.
- Android, emulator and physical device testing: not run, because the Android SDK is not set up on this machine.
- The F-Me2 draft work has since been included by merging `main`.

## Final run for review

- Code commit: b6d20b1.
- `flutter analyze --fatal-infos`: no issues.
- `flutter test --coverage`: 479 tests passed.
- Raw line coverage: 76.84% (2737/3562).
