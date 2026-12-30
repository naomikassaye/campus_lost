# AI Usage Disclosure — Milestone 2 and Final Milestone

## Tools used

| Tool | Version / model | Used for |
| --- | --- | --- |
| Claude | Sonnet 5.5 | Understanding code, debugging and development assistance (Milestone 2). |
| Claude | Sonnet 5.6 | Final-milestone code review, debugging and drafting assistance, as reported by the team. |
| Gemini | Model not specified | Maryamawit’s reported Git conflict resolution, emulator debugging and implementation assistance; detailed F-M4 examples are recorded below. |
| ChatGPT | GPT 5.6 (previously recorded); model not recorded for every interaction | Debugging, Git troubleshooting, code review and drafting assistance. |

The original Milestone 2 tool record is retained above.
For the final milestone, Naomi confirmed that all four
members used ChatGPT and Claude for review and drafting
assistance, including Claude Sonnet 5.6. Maryamawit also
reported Gemini assistance.

## What was generated and where

| File / function | Member | AI-use level | What the tool produced | What we changed | How we verified it |
| --- | --- | --- | --- | --- | --- |
| General implementation errors and Git commands | Naomi | 1 | Explanations of errors and Git troubleshooting guidance. | Applied the relevant suggestions to the project. | Checked Git status, command output and application behaviour. |
| Repository and integration PR reviews | Naomi | 2 | Feedback on existing code, including stale cache responses, failed cache operations and claim approval consistency. | Reported the findings to the feature owners and checked their fixes. | Ran independent regression tests, static analysis and the full Flutter test suite. |
| Shared foundation, Firebase setup and security rules (PRs #12, #13 and #18) | Naomi | 3 | Implementation suggestions, test drafts and documentation drafts. | Adapted the suggestions to the existing architecture and project requirements. | Ran Flutter analysis, Flutter tests and Firestore security tests. |
| Campus map corrections (PR #23) | Naomi | 3 | Suggested fixes for campus lookup restrictions and retry handling. | Restricted requests to approved campus IDs and checked the existing implementation. | Ran repository tests, widget tests and manual Android checks. |
| Feed and Report Item accessibility, screen_accessibility_test.dart and coverage tooling (PR #25) | Naomi | 3 | Suggestions and drafts for accessibility fixes, regression tests and coverage reporting. | Adapted the changes to the existing screens and strengthened the tests. | Ran 42 accessibility tests, large-text checks and coverage tool tests. |
| Atomic approval tests and submission documents (N4) | Naomi | 3 | Regression test drafts, documentation drafts and troubleshooting commands. | Reviewed the suggestions and corrected the documents using actual project results. | Verified 58 Firestore security tests, 279 Flutter tests and clean-clone setup. |
| Nominatim client and Item Details map (PRs #17 and #20) | Solyana | 1 | Claude explanations and troubleshooting guidance. | Applied the relevant guidance to the REST implementation. | Ran repository tests, widget tests and static analysis. |
| Drift cache, settings and cached repository (PRs #15, #21 and #24) | Meron | 1 | Claude and ChatGPT explanations and troubleshooting guidance. | Applied the relevant guidance to the persistence implementation. | Ran persistence tests, cache regression tests and static analysis. |
| Firebase Authentication and Firestore repositories (PRs #14 and #19) | Maryamawit | 1 | Claude explanations and troubleshooting guidance. | Applied the relevant guidance to the backend implementation. | Ran authentication and repository tests. |
| Firebase provider wiring and integration tests (PR #26) | Maryamawit | 3 | Provider and test drafts, as reported during N4 review. | Adapted the drafts to the repository interfaces and cache integration. | Ran provider tests, claim workflow tests, offline tests and static analysis. |

Level 1 means explanation only, Level 2 means reviewing
existing work, and Level 3 means drafting and verifying.

Each member is responsible for confirming that the listed
assistance matches their actual usage.

## Which tasks did we do without an assistant first?

We decided which application features to implement, divided
the work among the group and agreed on the implementation plan.

We discussed the repository architecture, backend requirements,
security requirements and responsibilities before working on
our individual tasks.

We made decisions based on the project requirements and
course material.

We were responsible for writing and reviewing code, running
the tests, checking the application, fixing problems and making
sure the final implementation worked together.

## Problems found in AI output

Some AI suggestions needed changes to fit the existing project
structure and repository interfaces.

A suggested PowerShell script for updating README.md caused
formatting problems when copied into the terminal. We corrected
the script and checked the resulting Git diff.

Some suggested documentation also needed changes because the
original development results and clean-clone results were
different. We recorded them separately using the actual
verification output.

We checked that incomplete features were not described as
completed and that local emulator testing was not described
as production verification.

## Final accessibility audit — F-S2 (PR #39)

**Date:** 27–28 December 2026

**Contributors:** Solyana Alemseged Zewdie (initial audit);
Naomi Kassaye Tuffa (integration assistance, follow-up
corrections and verification)

**AI tool:** ChatGPT

**AI-use level:** 2 — Review (Naomi's provisional self-assessment,
subject to confirmation against the course AI-use definitions).

### Files involved

- `lib/features/review_claims/presentation/widgets/claim_review_card.dart`
- `lib/features/profile/presentation/profile_screen.dart`
- `lib/features/review_claims/presentation/review_claims_screen.dart`
- `test/accessibility/screen_accessibility_test.dart`
- `test/accessibility/extended_screen_accessibility_test.dart`
- `.github/workflows/ci.yml`
- `ACCESSIBILITY.md`
- `AI_USAGE.md`

### What the AI produced and what we changed

AI assistance included reviewing existing accessibility code, troubleshooting failed tests and helping draft and revise the audit documentation.

Solyana initiated the final accessibility audit and encountered
integration difficulties. Naomi assisted with resolving those
problems, implemented the later corrections and completed the
follow-up verification.

The later changes included:

- Responsive Wrap-based action layouts for claim review and
  Profile cache confirmation controls.
- Vertical theme and claim-status selectors on narrow screens
  at large text sizes, while retaining horizontal selectors
  in the other tested configurations.
- A full-width vertical claim-status selector to prevent label
  clipping.
- Scroll-aware accessibility regression checks that position
  controls appropriately before measuring touch targets.
- Explicit assertions of the expected orientation of the
  Profile and Review Claims selectors.
- Dedicated CI runs of the original accessibility suite at
  360dp and 900dp, in addition to its default-width execution
  in the full test suite.

### Problems found in AI output

An AI-suggested adjustment to the Profile accessibility test
did not initially position all relevant controls correctly.

Naomi inspected the test failures. The accessibility guideline assertions
were retained rather than removed or weakened. The corrected
suite passed all 160 scenarios.

### Human verification

Naomi ran the following checks locally on the final
selector-regression revision, `2f56f72`, on 28 December 2026:

| Verification | Result |
| --- | --- |
| Flutter static analysis | No issues |
| Original accessibility suite at 360dp | 42 passed, 0 failed |
| Original accessibility suite at 900dp | 42 passed, 0 failed |
| Extended accessibility suite | 160 passed, 0 failed |
| Full Flutter test suite with coverage | 606 passed, 0 failed |
| Lines covered | 2693 of 3573 |
| Line coverage | 75.37% |

The Profile and Review Claims feature suites also passed
29 tests during the preceding layout-correction work.

The final results supersede the earlier results recorded at
revision `1f8330d` (75.34% line coverage). They were obtained
from actual local test execution, not predicted or generated
by AI. CI on the final pull request revision remains to be
confirmed.

### Manual verification and limitations

Naomi completed selected visual checks on the Android emulator,
including the corrected Profile and Review Claims selectors at
large text sizes. Selected dark-theme, TalkBack and focus-order
checks were also reported successful.

The manual development build included the local integration
merge `a6b8ee5`, incorporating the Other-category change from
PR #44 (`29fbf5a`), together with the later accessibility layout
corrections. This allowed existing synthetic test data to load.
The manual verification preceded the final test-only
selector-orientation assertion in `2f56f72`.

The selected manual checks do not establish full TalkBack,
focus-order or accessibility coverage of every screen and
state. Remaining limitations are documented in
`ACCESSIBILITY.md`. Profile is within Meron's feature
ownership, and cross-owner acknowledgement remains to be
confirmed in PR #39.

The contributors remain responsible for reviewing the AI
suggestions, the implemented code, test quality and the
accuracy of the audit documentation.


## Final user testing and usability improvements — F-S3 (PRs #44 and #45)

**Date:** 28–29 December 2026

**Contributor:** Naomi Kassaye Tuffa

**AI tool:** ChatGPT

**AI-use level:** 3 — Draft and verify.

### Scope of assistance

AI assistance was used during the review of usability
improvements, troubleshooting, regression test preparation
and revision of the user testing documentation.

| Files / work | AI assistance | Human contribution and verification |
| --- | --- | --- |
| Item category and registration improvements (PR #44) | Implementation suggestions, regression test drafts and troubleshooting guidance. | Naomi implemented and reviewed the changes, executed the tests and verified application behaviour. |
| `USER_TEST.md` (PR #45) | Suggested usability tasks, report structure, documentation drafts and revisions following peer review. | Naomi recruited participants, obtained consent, moderated both sessions and recorded actual observations. |
| `README.md` and `RELEASE.md` | Reviewed documentation and suggested corrections concerning category compatibility and production rules deployment. | Naomi checked the documentation against the implementation and known limitations. |
| Git and peer-review corrections | Provided troubleshooting commands and suggestions for addressing review findings. | Naomi executed the commands, inspected the results and verified the corrections. |

### Files involved

- `USER_TEST.md`
- `README.md`
- `RELEASE.md`
- `AI_USAGE.md`
- `MILESTONE.md`
- `firestore.rules`
- `lib/features/report_item/domain/models/report_item_enums.dart`
- `lib/features/auth/presentation/widgets/auth_form.dart`
- `test/features/auth/auth_form_test.dart`
- `test/features/image_labelling/category_suggestion_test.dart`
- `test/features/report_item/report_draft_recovery_test.dart`
- `tool/firestore_rules_tests/firestore.rules.test.mjs`
- `test/features/report_item/report_draft_local_data_source_test.dart`

### Human verification

Naomi personally conducted two moderated usability sessions
with anonymized volunteers who agreed to anonymous
documentation of their feedback.

P01 was tested on 28 December 2026 at revision `c939066`.
The implemented improvements were subsequently retested
at revision `29fbf5a`.

P02 was tested on 29 December 2026 at revision `b2bac8e`.

Verification of PR #44 included:

- Successful participant retesting of password guidance.
- Successful manual verification of the Other category.
- 448 Flutter tests passed on the final verified PR branch.
- 75.29% line coverage.
- 65 Firestore security rules tests passed.
- No Flutter static analysis issues.
- Successful Flutter and Firestore CI checks.

PR #44 was merged at revision
`8b3674ca6fe1d7b40335ff7853ceb0ce7d7a19e1`.

Participant observations, consent, feedback and verification
results were supplied by Naomi through actual testing.

AI was not used to simulate participants or generate
fictional usability testing results.

### Problems and corrections

The initial documentation required corrections to distinguish
participant enquiries and functional coverage limitations
from directly observed usability problems.

The initial report also described PR #44 as open and
mergeable. This wording was updated using the actual
GitHub merge record after the pull request was merged.

Following peer-review feedback, Naomi conducted a second
participant session, which identified two additional
problems:

- An application freeze following gallery image selection.
- Difficulty locating the theme selector.

The documentation was reviewed to ensure that successful
draft recovery was not presented as a permanent fix for
the application freeze.

The proposed theme discoverability improvement was also
recorded as pending rather than completed.

All reported testing results and implementation statuses
were checked against the actual observations and available
verification evidence.

### Contribution ownership

F-S3 was originally allocated to Solyana Alemseged Zewdie.

On 27 December 2026, during a team meeting on Telegram,
the team agreed to reassign F-S3 to Naomi Kassaye Tuffa.

Naomi conducted the usability sessions, implemented the
improvements in PR #44 and prepared the usability testing
report and supporting evidence in PR #45.

Naomi remains responsible for the accuracy of the reported
observations, implementation and verification evidence.

## Final production readiness and Android release — F-N4 (PR #47)

**Date:** 28–30 December 2026

**Contributor:** Naomi Kassaye Tuffa

**AI tool:** ChatGPT

**AI-use levels:** 2 — Review; 3 — Draft and verify,
where drafting assistance was used.

### Files involved

- `.gitignore`
- `android/app/build.gradle.kts`
- `firestore.rules`
- `tool/firestore_rules_tests/firestore.rules.test.mjs`
- `RELEASE.md`
- `AI_USAGE.md`
- `MILESTONE.md`

### Scope of assistance

| Area | AI-use level | AI assistance | Human contribution and verification |
| --- | --- | --- | --- |
| Android release signing | 3 | Configuration review, validation task drafts and troubleshooting. | Naomi configured signing, generated the release keystore and verified the signed APK. |
| Credential protection | 2 | Reviewed signing credential storage and repository ignore rules. | Naomi maintained private signing files outside the repository and checked tracked files. |
| Firestore security rules | 3 | Reviewed photo-reference validation and provided regression test drafts. | Naomi applied the corrections, reviewed the rules and executed the security tests. |
| Android manifest | 2 | Reviewed production manifest output and networking configuration. | Naomi generated and inspected the merged manifest. |
| Regression verification | 2 | Reviewed test output and identified verification gaps. | Naomi executed the tests and inspected the actual results. |
| Release documentation | 3 | Assisted with drafting and reviewing verification evidence and limitations. | Naomi checked the documentation against actual implementation and test results. |
| Git integration | 2 | Reviewed merge conflicts and provided troubleshooting guidance. | Naomi resolved conflicts and verified the integrated changes. |

### Problems found and corrections

Review of the Android signing configuration identified
a duplicated buildTypes block and formatting issues.

The duplicate configuration was removed, and explicit
production signing configuration validation was introduced.

Naomi verified that the validation task succeeded when
the required configuration was available and failed when
the configuration was unavailable.

The private signing configuration was restored after
the negative test.

Review of the Firestore rules also identified missing
photo-reference ownership validation and mandatory photo
references for new Found reports.

The rules were strengthened and verified through regression
testing while preserving legitimate status transitions
for existing reports.

### Human verification

The initial signed Android release candidate was built
using signing configuration revision `49db33d`.

APK signature verification, installation and application
startup were successful.

Pre-final-integration verification was performed on
29 December 2026 at revision `213c50c`.

| Verification | Result |
| --- | --- |
| Flutter static analysis | No issues found |
| Flutter regression suite | 685 passed |
| Lines covered | 2893 of 3772 |
| Line coverage | 76.70% |
| Firestore security rules tests | 86 passed |
| Storage security rules tests | 4 passed |
| Story 4 Android device integration | Passed |
| GitHub CI | 3 of 3 checks passed |
| Production merged manifest generation | Passed |
| Production cleartext traffic | Disabled |

### Additional peer-review verification — 30 December 2026

The additional Firestore regression tests verified on
30 December 2026 were committed at revision `ec044eb`.

The release documentation was corrected to distinguish
signing configuration-presence checks from independent
validation of passwords and key aliases.

Naomi inspected both production release Gradle task graphs
using dry-run commands and confirmed that APK assembly
and App Bundle generation include the signing validation
task.

The dry-run checks did not generate additional signed
release artifacts.

Source inspection also confirmed that the application's
generated photo-reference format matches the Firestore
validation rule.

Three additional Firestore regression tests were added
following peer review:

- Rejection of references containing extra path segments.
- Rejection of uppercase hexadecimal photo identifiers.
- Rejection of photo-reference modifications during
  custodian status updates.

Naomi reviewed the additional tests and executed the
complete Firestore security rules suite.

| Verification | Result |
| --- | --- |
| Production APK signing task dependency | Confirmed |
| Production App Bundle signing task dependency | Confirmed |
| Photo-reference format compatibility | Confirmed by source inspection |
| Firestore security rules tests | 89 passed |
| Failed tests | 0 |
| Skipped tests | 0 |

These results were obtained through actual local execution.
They extend the earlier pre-integration verification and
do not establish verification of the final integrated
production release.

Further peer review identified that both release flavours
initially used the dedicated production signing configuration.

Signing configurations were separated by flavour. A
subsequent Gradle task-graph inspection identified an
unnecessary production validation dependency in the
development release path.

The dependency was restricted to production-specific
signing and packaging tasks.

Naomi inspected the Gradle signing report and repeated
the task-graph checks, confirming the intended signing
assignments and validation dependency isolation.

Final signed artifact verification was pending at this
pre-integration stage; see the final integration section
for the subsequent successful signed APK verification.

### Privacy and limitations

Private signing credentials are maintained outside
the Git repository and are not included in the release
documentation.

The production Firebase project remains on the Spark
plan. Production Cloud Storage access is unavailable
under the selected billing configuration.

The initial signed release candidate has been verified.

At this pre-integration stage, integrated verification,
production backend verification, secure signing-key backup
confirmation and distribution remained outstanding.

### Contribution ownership

Naomi Kassaye Tuffa is responsible for the F-N4
contribution, including Android release signing,
Firestore security rule corrections, regression
verification and release documentation.

The contributor remains responsible for understanding
the implementation, reviewing AI-assisted changes
and ensuring the accuracy of the verification evidence.

## Offline workflow integration verification — Story 8 (PR #48)

**Date:** 29–30 December 2026

**Contributor:** Naomi Kassaye Tuffa

**AI tool:** ChatGPT

**AI-use levels:** 2 — Review; 3 — Draft and verify,
where drafting assistance was used.

### Files involved

- `integration_test/offline_workflow_test.dart`
- `.github/workflows/story4-device.yml`
- `README.md`
- `AI_USAGE.md`

### Scope of assistance

| Area | AI-use level | AI assistance | Human contribution and verification |
| --- | --- | --- | --- |
| Persistence architecture | 2 | Reviewed existing database, draft and image-storage implementations. | Naomi inspected the existing application code and confirmed the dependencies used by the test. |
| Integration test | 3 | Drafted integration scenarios and suggested assertions for draft saving, photo recovery and submission. | Naomi reviewed and applied the changes, executed the device tests and corrected failures. |
| Failure-path evidence | 2 | Reviewed existing regression tests and their assertions. | Naomi executed the targeted test suites and recorded the results. |
| Android CI configuration | 3 | Suggested workflow configuration to execute both device tests and propagate failures. | Naomi updated the workflow and inspected the changes. |
| Documentation | 3 | Assisted with drafting and revising verification evidence and limitations. | Naomi checked the documentation against actual implementation and test output. |
| Emulator test-data cleanup | 3 | Assisted with drafting targeted cleanup logic, emulator access safeguards and cleanup error handling. | Naomi reviewed and applied the changes, corrected a syntax error and executed the updated Android integration test and static analysis. |

### Problems found and corrections

The original integration test called `saveDraftNow()`
directly after tapping Save Draft. This established
database persistence but did not independently verify
the button interaction.

Following peer review, the test was corrected to
isolate explicit saving from automatic draft saving.

The updated test removes the previously auto-saved
database row as test setup while preserving the
populated form and photo file. It verifies that the
row is absent before tapping Save Draft and that the
expected row is persisted afterward.

The direct save-method invocation was removed.

The original Lost-report scenario did not include a
photo. The revised integration test uses a synthetic
photo in a Found report and verifies real file
persistence, draft restoration, Storage upload,
Firestore reference persistence and downloaded image
contents.

An AI-assisted keyboard-handling suggestion initially
used `tester.testTextInput.hide()`. This caused an
assertion failure on the Android integration binding.

The test was corrected to unfocus the active text
field using `FocusManager`, and the updated Android
integration test subsequently passed.

Further peer review identified that remote Firebase
emulator resources were not removed after the test.

Targeted cleanup was added for the synthetic test
account, Firestore documents, uploaded photo and
pending submission information.

An extra closing brace introduced during the cleanup
revision was identified and corrected.

The revised integration test completed successfully,
including the cleanup block, and static analysis
reported no issues.

No production application code changes were required.

### Human verification

| Verification | Result |
| --- | --- |
| Original Android integration test revision | `defb228` |
| Original CI configuration revision | `6d04f95` |
| Updated test and CI configuration revision | `88da09e` |
| Verification date | 30 December 2026 |
| Updated Android integration test | 1 passed |
| Targeted regression tests | 21 passed |
| Flutter static analysis | No issues found |
| Git whitespace checks | Passed |
| Emulator cleanup implementation revision | `7cd1a87` |
| Cleanup-inclusive Android integration test | 1 passed (43 seconds) |
| Firebase emulator command exit code | 0 |
| Post-cleanup static analysis | No issues found |
| Post-cleanup Git whitespace checks | Passed |

The targeted regression tests cover failed submission,
draft and form retention, photo-upload retry,
submission identifier reuse and duplicate-report
prevention.

Naomi executed the verification commands and inspected
the actual results before committing the updated tests.

### Remaining limitations

The Android integration test simulates Firestore
connectivity loss rather than complete device network
disconnection.

The test uses a fake image picker with a real synthetic
image file. Draft storage, photo-file persistence,
Storage uploads and Firestore operations use the actual
implementations.

Reopening the database and recreating the application
and provider tree verifies file-backed persistence but
does not establish full Android process-death recovery.

The complementary failure-path tests use fakes or
in-memory dependencies. They are not a single
end-to-end device failure-and-retry scenario.

Targeted cleanup covers tracked resources and
recoverable partial submissions. Independent
post-cleanup inspection and recovery from every
possible interruption were not verified.

At this stage, updated CI verification and integrated
compatibility were pending; the subsequent local integrated
device run is recorded below.

The contributor remains responsible for understanding
the integration test, its assertions, the CI
configuration and the accuracy of the reported evidence.

## F-M4 authentication, claims and verification (final phase)

**Date:** 28-30 December 2026

**Contributor:** Maryamawit Lemma

**AI tools:** Claude (Sonnet 5.6, claude.ai); Gemini (used for Git merge
conflict resolution, debugging emulator/device test failures, and fixing
`offline_workflow_test.dart` email verification).

**AI-use level:** 3 (drafted by the assistant, then checked and adapted).

| Files | What the assistant drafted |
| --- | --- |
| `lib/features/auth`, `lib/features/claim`, `lib/features/review_claims` | Custom-claim role, university account check, verification screen and email failure handling, receipt view, duplicate claim guard, winner record |
| `lib/features/feed` (campus filter, providers) | Campus filter and unverified-account guards |
| `firestore.rules`, `storage.rules`, `tool/firestore_rules_tests` | Rules changes and rules tests |
| `tool/admin/set_custodian.mjs` | Custom-claim script |
| `test/`, `integration_test/` (F-M4 files) | Unit, widget, accessibility and device tests |
| `README.md`, `PRIVACY.md`, `docs/F-M4_MIGRATION.md` | Documentation drafts |

Parts of the email verification repository, controller, router and rules code
were written by me before the assistant completed them.

### Problems found in AI output

- An earlier fix package left the `other` category out of `firestore.rules`. It was caught in review and restored.
- `integration_test/ai_found_report_test.dart` and `integration_test/lost_report_test.dart` called `tester.testTextInput.hide()`, which threw an `'isRegistered': is not true` assertion failure on Android `IntegrationTestWidgetsFlutterBinding`; I replaced both with `FocusManager.instance.primaryFocus?.unfocus()`.
- `tool/firestore_rules_tests/firestore.rules.test.mjs` called `deleteField()` without importing it from `firebase/firestore`, which failed when running the rules suite until fixed.

### My own checks and changes

Merged `main` (including PRs #39, #41, #42, #44, #45, #47, and #48), resolved merge conflicts in `review_claims_screen.dart`, `firestore.rules.test.mjs`, `pubspec.yaml`, and `AI_USAGE.md`, fixed the integration text-input unfocus bug, fixed the missing `deleteField` import, updated `integration_test/offline_workflow_test.dart` so Story 8 registration completes email verification against the Auth emulator, and ran all static analysis, unit/widget/coverage, Firestore/Storage rules, and Android emulator integration suites locally.

### Human verification

Maryamawit ran the following checks locally on the final F-M4 code revision
on 30 December 2026:

| Verification | Result |
| --- | --- |
| Flutter static analysis (`flutter analyze --fatal-infos`) | No issues |
| Full Flutter test suite with coverage (`flutter test --coverage`) | 743 passed, 0 failed |
| Lines covered | 3133 of 4022 |
| Line coverage | 77.90% |
| Firestore security rules suite (`demo-campuslost`) | 111 passed, 0 failed, 0 skipped |
| Storage security rules suite (`demo-campuslost`) | 6 passed, 0 failed, 0 skipped |
| Device integration tests (`emulator-5554`, `--dart-define=WIPE_EMULATORS=true`) | 7 passed, 0 failed |

The device integration run executed all seven suites
(`ai_found_report_test.dart`, `auth_test.dart`, `claim_workflow_test.dart`,
`found_match_test.dart`, `lost_report_test.dart`, `offline_workflow_test.dart`,
and `search_map_test.dart`) against the local Firebase Auth, Firestore, and
Storage emulators and `tool/campus_rest_server/server.mjs`.

These results replace the earlier test runs on PR #46. Every number comes from
running the commands on my computer, not from an AI guess. GitHub CI still
needs to be checked after pushing the final commit.

## Final integration and submission verification

**Date:** 30 December 2026

**Contributor:** Naomi Kassaye Tuffa

**AI tool:** ChatGPT

**AI-use levels:** 2 — Review; 3 — Draft and verify,
where drafting assistance was used.

### Scope of assistance

| Area | AI-use level | AI assistance |
| --- | --- | --- |
| Integrated verification | 2 | Suggested verification commands and reviewed actual test output. |
| Release troubleshooting | 2 | Reviewed the production build failure and suggested a clean rebuild. |
| Documentation | 3 | Assisted with drafting and revising integrated verification evidence, project status, limitations and rubric self-assessment. |
| Presentation (separate from PR #49) | 3 | Assisted with drafting presentation slides, workflow diagrams and speaker notes. |
| PR #49 peer-review follow-up | 3 | Assisted with reconciling privacy, milestone, AI-use, release and README documentation against supplied source documents, PR records and verification output. |

### Files involved

- `README.md`
- `MILESTONE.md`
- `RELEASE.md`
- `AI_USAGE.md`
- `PRIVACY.md` (PR #49 peer-review follow-up)

### Problems found and corrections

The initial AI-suggested production build command used
`--no-pub` after the Android integration tests.

The build failed because the generated Android plugin
registrant referenced the integration test plugin.
Stale generated plugin registration was identified as
the suspected cause. A clean rebuild with dependency
resolution enabled successfully produced the signed
production APK without application source-code changes.

Documentation drafts were checked against actual test
output to distinguish earlier peer-review results,
independent integrated verification and outstanding
production release requirements.

### Human verification

Naomi independently executed verification commands in a
separate repository clone at revision `654d68b`.

The recorded results were:

- Flutter static analysis: no issues.
- Flutter automated tests: 743 passed.
- Line coverage: 77.90%.
- Firestore security rules tests: 111 passed.
- Storage security rules tests: 6 passed.
- Android integration tests: 7 passed.

Naomi reviewed the command output, inspected documentation
changes and retained responsibility for the accuracy of
the reported evidence.

The Drift database instance warning and SQLite cache-clearing
failure observed during Story 4 were retained in the
verification record.

Synthetic emulator account information and emulator-only
verification links appeared in debugging output.

At revision `654d68b`, Naomi built the signed production
APK, verified its v2 signature, installed and launched it
on the Android emulator, visually confirmed the expected
screen, and verified that the preserved copy matched the
built APK SHA-256. See `RELEASE.md`. Physical-device
verification, final revision rebuild and verification,
GitHub release attachment and final-tag CI remain pending.
Secure signing-key backup and production backend deployment
and workflow verification remain separate outstanding work.

## Additional final milestone AI-use disclosures

On 30 December 2026, Naomi reported the team's confirmed
use of ChatGPT and Claude, including Sonnet 5.6, for review
and drafting assistance during the final milestone. She
also confirmed that Maryamawit's documented F-M4 tools
and assistance extended to her other final-milestone PRs;
Gemini is recorded for Maryamawit only.

**Levels:** 2 — review of existing work; 3 — drafting
followed by human checking and adaptation. Level 3
applies wherever an assistant drafted implementation,
tests or documentation; review-only interactions are
Level 2. The detailed earlier disclosures remain in
place. The table below records the reported assistance
by contribution scope, not exclusive file ownership or
a claim that every file in a PR was AI-generated.

| Contributor and PR | Contribution / affected files or areas | AI tools and level | Reported assistance and human verification evidence |
| --- | --- | --- | --- |
| Naomi — #28 | CI workflow (`.github/workflows/ci.yml`), README and coverage checks | ChatGPT, Claude; 2/3 | Review and drafting assistance for CI setup and troubleshooting; Maryamawit's formal review confirmed formatting, whitespace, lockfile, Flutter and rules checks passed. |
| Naomi — #29 | Android flavour configuration, manifest and environment wiring | ChatGPT, Claude; 2/3 | Configuration review and drafting assistance; Maryamawit verified both debug flavours built, installed side by side and selected the intended Firebase environments at revision `4a4efda`. |
| Naomi — #33 | Camera and gallery service, report photo upload, `lib/features/report_item/`, Storage rules, tests and release documentation | ChatGPT, Claude; 2/3 | Implementation, error-handling and test review/drafting assistance; Naomi recorded emulator and regression evidence in RELEASE.md, and Meron recorded successful Flutter tests and review findings. |
| Naomi — #43 | `DECISIONS.md` and presentation planning | ChatGPT, Claude; 2/3 | Review and drafting assistance for architecture decisions, documentation and presentation planning; Naomi retained responsibility for checking the decisions against the actual implementation. |
| Meron — #32 | Cache reliability and persistence, including `cached_item_repository.dart` and local data-source tests | ChatGPT, Claude; 2/3 | Code review, troubleshooting and drafting assistance; Naomi independently reviewed the concurrency corrections and verified 373 passing tests, 79.92% coverage and clean analysis. |
| Meron — #37 | Persistent offline drafts, local draft database and image persistence in `lib/features/report_item/` | ChatGPT, Claude; 2/3 | Implementation and review/drafting assistance; draft persistence, recovery and photo persistence were subsequently exercised by the integrated Story 8 test. |
| Meron — #41 | Failure-path regression tests | ChatGPT, Claude; 2/3 | Test drafting and review assistance; regression evidence is included in the integrated Flutter test run and documented failure-path evidence. |
| Meron — #42 | Possible-match workflow and linking Lost and Found reports | ChatGPT, Claude; 2/3 | Implementation and review/drafting assistance; the linked-report workflow was exercised by the integrated Story 4 device test. |
| Solyana — #31 | Branding assets, Android launcher icons and splash resources | ChatGPT, Claude; 2/3 | Review and drafting assistance for branding integration; Naomi and Maryamawit requested corrections, and Maryamawit subsequently approved the regenerated assets and verified both Android flavours. |
| Solyana — #39 | Accessibility audit and related evidence | ChatGPT, Claude; 2/3 | Review and drafting assistance for the audit; Naomi's separately documented follow-up independently exercised responsive layout, semantics, contrast and enlarged-text accessibility tests. |
| Maryamawit — #30 | On-device image labelling service, bundled classifier, training/evaluation and AI feature documentation | ChatGPT, Claude Sonnet 5.6, Gemini; 2/3 | Review and drafting assistance; Naomi independently reviewed inference, consent checks, manual category control and the model limitations, and approved the corrected documentation. |
| Maryamawit — #34 | AI consent and category suggestion form, `lib/features/image_labelling/`, report-item widgets and supporting tests | ChatGPT, Claude Sonnet 5.6, Gemini; 2/3 | Review and drafting assistance; Meron independently reported clean analysis and 350 passing Flutter tests, and approved through a PR discussion comment. |
| Maryamawit — #40 | REST server configuration, `tool/campus_rest_server/`, repository wiring and supporting tests | ChatGPT, Claude Sonnet 5.6, Gemini; 2/3 | Review and drafting assistance; Naomi formally approved environment isolation, failure/retry behaviour, endpoint validation and regression tests. The standalone Node suite later passed 17 tests. |
| Maryamawit — #46 | Authentication, claims, security enforcement and integrated tests | ChatGPT, Claude Sonnet 5.6, Gemini; 2/3 | Review and Level 3 drafting assistance; detailed generated files, corrections and human checks are in the F-M4 section above. |

Verification results in this table distinguish contributors'
reported AI use from independent reviewer and integrated
test evidence. No missing PR-specific AI error is invented;
actual errors and corrections are retained in the detailed
disclosures above. Exact file-level authorship remains
available in the linked PR histories and MILESTONE.md.

The previously signed individual declarations are preserved.
This reported final-milestone supplement does not create a
new signature or change the existing declarations about
passwords, keys or personal information. Each member remains
responsible for confirming their disclosure and explaining
their own work.

## Individual declaration

The following files are examples of each member's own
contributions. Some files were modified by more than one
member.

The lists do not mean that every listed file was generated
or reviewed by AI. The individual Milestone 2 contribution lists and final
milestone PR records are available in MILESTONE.md.
The additional final milestone disclosures above supplement
the original signed declarations and identify final-milestone
contributions for each member. They do not create new signatures.

### Naomi Kassaye Tuffa

- lib/core/errors/app_exception.dart
- lib/core/router/app_router.dart
- lib/core/widgets/error_retry_view.dart
- lib/core/widgets/loading_view.dart
- lib/features/feed/domain/item_local_data_source.dart
- lib/features/feed/presentation/feed_screen.dart
- lib/features/item_details/data/nominatim_place_repository.dart
- test/accessibility/extended_screen_accessibility_test.dart
- lib/features/review_claims/presentation/widgets/claim_review_card.dart
- lib/features/review_claims/presentation/review_claims_screen.dart
- lib/features/profile/presentation/profile_screen.dart
- .github/workflows/ci.yml
- lib/features/item_details/presentation/place_section.dart
- lib/features/report_item/presentation/widgets/report_type_selector.dart
- lib/main.dart
- firebase.json
- firestore.rules
- test/accessibility/screen_accessibility_test.dart
- tool/coverage_summary.dart
- test/tool/coverage_summary_test.dart
- tool/firestore_rules_tests/firestore.rules.test.mjs
- README.md
- PRIVACY.md
- ACCESSIBILITY.md
- RELEASE.md
- MILESTONE.md
- AI_USAGE.md
- USER_TEST.md
- integration_test/offline_workflow_test.dart
- .github/workflows/story4-device.yml
- lib/features/report_item/domain/models/report_item_enums.dart
- lib/features/auth/presentation/widgets/auth_form.dart
- test/features/auth/auth_form_test.dart
- test/features/image_labelling/category_suggestion_test.dart
- test/features/report_item/report_draft_recovery_test.dart
- test/features/report_item/report_draft_local_data_source_test.dart

### Solyana Alemseged Zewdie

- lib/features/item_details/data/models/nominatim_place_dto.dart
- lib/features/item_details/data/services/nominatim_service.dart
- lib/features/item_details/data/nominatim_place_repository.dart
- lib/features/item_details/presentation/place_lookup_provider.dart
- lib/features/item_details/presentation/place_section.dart
- lib/features/item_details/presentation/item_details_screen.dart
- test/features/item_details/data/nominatim_place_repository_test.dart
- test/features/item_details/presentation/place_section_test.dart

### Meron Mulugeta Mehari

- lib/features/feed/data/local/app_database.dart
- lib/features/feed/data/local/cached_items.dart
- lib/features/feed/data/local/drift_item_local_data_source.dart
- lib/features/feed/data/cached_item_repository.dart
- lib/features/profile/data/shared_preferences_settings_repository.dart
- lib/features/profile/data/shared_preferences_cache_maintenance.dart
- lib/features/profile/data/combined_cache_maintenance.dart
- lib/core/theme/theme_mode_provider.dart
- test/features/feed/drift_item_local_data_source_test.dart
- test/features/feed/cached_item_repository_test.dart
- test/features/profile/shared_preferences_repositories_test.dart
- test/features/profile/combined_cache_maintenance_test.dart
- test/flows/cached_feed_offline_test.dart

### Maryamawit Lemma

- lib/core/firebase/firebase_enabled_provider.dart
- lib/core/firebase/firestore_helpers.dart
- lib/features/auth/data/firebase_auth_repository.dart
- lib/features/auth/presentation/providers/auth_providers.dart
- lib/features/feed/data/firestore_item_repository.dart
- lib/features/feed/data/dto/item_dto.dart
- lib/features/feed/data/cached_item_repository.dart
- lib/features/claim/data/firestore_claim_repository.dart
- lib/features/claim/data/dto/claim_dto.dart
- lib/features/claim/presentation/providers/claims_provider.dart
- lib/features/claim/presentation/claim_form_screen.dart
- lib/features/feed/presentation/providers/items_provider.dart
- lib/features/review_claims/presentation/providers/review_claims_providers.dart
- test/features/auth/firebase_auth_repository_test.dart
- test/features/claim/data/firestore_claim_repository_test.dart
- test/features/feed/data/firestore_item_repository_test.dart
- test/features/claim/approval_cache_review_test.dart
- test/flows/student_submits_claim_test.dart
- test/flows/custodian_approves_claim_test.dart
- test/flows/cached_feed_offline_test.dart
- lib/features/auth/presentation/verify_email_screen.dart
- lib/features/review_claims/presentation/widgets/receipt_card.dart
- storage.rules
- tool/admin/set_custodian.mjs
- docs/F-M4_MIGRATION.md
- integration_test/support/harness.dart
- integration_test/auth_test.dart
- integration_test/ai_found_report_test.dart
- integration_test/lost_report_test.dart
- integration_test/search_map_test.dart
- integration_test/claim_workflow_test.dart
- test/features/auth/university_account_test.dart
- test/features/auth/email_verification_test.dart
- test/accessibility/receipts_and_campus_accessibility_test.dart

### Declaration

| Name | I wrote or reviewed and can explain these files | I entered no passwords, keys or personal data into an AI tool (yes/no) | Signature |
| --- | --- | --- | --- |
| Naomi Kassaye Tuffa | N1, N2, N3, campus map corrections, S3, N4, F-S2 follow-up corrections, F-S3, F-N4 and Story 8 integration verification contributions listed above | No — synthetic development-test email addresses and passwords, together with contributor names, were shared during debugging and documentation assistance. No private API keys, access tokens, Firebase service-account credentials, release signing credentials or real user account passwords were shared with AI tools. | Naomi Kassaye Tuffa |
| Solyana Alemseged Zewdie | S1 and S2 contributions listed above | Yes | Solyana Alemseged Zewdie |
| Meron Mulugeta Mehari | Me1, Me2 and Me3 contributions listed above | Yes | Meron Mulugeta Mehari |
| Maryamawit Lemma | M1, M2, M3 and F-M4 contributions listed above | Yes | Maryamawit Lemma |

Original Milestone 2 declaration date: 22 December 2026.

Last updated: 30 December 2026 (F-S2 accessibility,
F-S3 usability testing, F-N4 release preparation,
F-M4 authentication and claims, Story 8 integration,
and final submission verification).

The Milestone 1 disclosure remains available through the
original `m1` tag.
