# AI Usage Disclosure - Milestone 2

## Tools used

| Tool | Version / model | Used for |
| --- | --- | --- |
| Claude | Sonnet 5.5 | Understanding code, debugging and development assistance. |
| ChatGPT | GPT 5.6 | Debugging, Git troubleshooting, code review and drafting assistance. |

Claude was used by all four group members. ChatGPT was
used by Naomi and Meron.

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

## Individual declaration

The following files are examples of each member's own
contributions. Some files were modified by more than one
member.

The lists do not mean that every listed file was generated
or reviewed by AI. The complete individual contribution lists
are available in Appendix A of MILESTONE.md.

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

### Declaration

| Name | I wrote or reviewed and can explain these files | I entered no passwords, keys or personal data into an AI tool (yes/no) | Signature |
| --- | --- | --- | --- |
| Naomi Kassaye Tuffa | N1, N2, N3, campus map corrections, S3 and N4 contributions listed above | No, synthetic test credentials and contributor information appeared in debugging logs | Naomi Kassaye Tuffa |
| Solyana Alemseged Zewdie | S1 and S2 contributions listed above | Yes | Solyana Alemseged Zewdie |
| Meron Mulugeta Mehari | Me1, Me2 and Me3 contributions listed above | Yes | Meron Mulugeta Mehari |
| Maryamawit Lemma | M1, M2 and M3 contributions listed above | Yes | Maryamawit Lemma |

Original Milestone 2 declaration date: 22 December 2026.

Last updated: 28 December 2026 (F-S2 accessibility audit
and AI usage disclosure).

The Milestone 1 disclosure remains available through the
original `m1` tag.


## Final production readiness and Android release — F-N4 (PR #47)

**Date:** 28–29 December 2026

**Contributor:** Naomi Kassaye Tuffa

**AI tool:** ChatGPT

**AI-use level:** 2 — Review (contributor's self-assessment).

### Files involved

- `.gitignore`
- `android/app/build.gradle.kts`
- `firestore.rules`
- `tool/firestore_rules_tests/firestore.rules.test.mjs`
- `RELEASE.md`
- `AI_USAGE.md`
- `MILESTONE.md`

### Scope of assistance

AI assistance supported implementation review, security
analysis, troubleshooting, test preparation and
documentation review during production release preparation.

| Area | AI assistance | Human contribution and verification |
| --- | --- | --- |
| Android release signing | Reviewed signing configuration, suggested validation task drafts and identified configuration issues. | Naomi generated the release keystore, configured signing and verified the resulting APK. |
| Credential protection | Reviewed signing credential storage and repository ignore rules. | Naomi stored private signing files outside the repository and verified that they were not tracked. |
| Firestore security rules | Reviewed photo-reference validation and suggested corrections and regression test drafts. | Naomi implemented the changes, reviewed their behaviour and executed the security tests. |
| Android manifest | Reviewed production manifest output and development networking configuration. | Naomi generated and inspected the merged production manifest. |
| Regression verification | Assisted with interpreting test results and identifying verification gaps. | Naomi executed the tests and inspected the actual results. |
| Release documentation | Assisted with drafting, reviewing and organizing verification evidence and limitations. | Naomi checked the documentation against the implemented features and actual verification results. |
| Git integration | Reviewed merge conflicts and provided troubleshooting guidance. | Naomi resolved conflicts and verified the integrated changes. |

### Problems found and corrections

Review of the Android signing configuration identified
a duplicated buildTypes block and formatting issues.

The duplicate configuration was removed, and explicit
production signing validation was introduced.

Naomi verified that the signing validation task succeeded
with the required private configuration and failed with
a clear error when that configuration was unavailable.

The private signing configuration was restored following
the negative test.

Review of the Firestore security rules identified missing
validation for photo-reference ownership and mandatory
photo references for new Found reports.

The rules were strengthened and verified through regression
testing. Existing legitimate status transitions remained
supported for legacy reports without photos.

### Human verification

The initial signed Android release candidate was built
using signing configuration revision `49db33d`.

APK signature verification, installation and application
startup were completed successfully.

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

Naomi personally executed the verification commands,
reviewed test output, inspected application behaviour
and confirmed the GitHub Actions results.

All reported verification results were obtained through
actual execution. No test results were fabricated or
predicted by AI.

### Privacy and limitations

Private signing credentials were maintained outside
the repository and were not included in the release
documentation.

The production Firebase project remains on the Spark
plan. Production Cloud Storage access is unavailable
under the selected billing configuration.

The initial signed release candidate has been verified.
Final integrated verification, production backend
verification, secure signing-key backup confirmation
and final distribution remain outstanding.

### Contribution ownership

Naomi Kassaye Tuffa is responsible for the F-N4
contribution, including Android release signing,
security rule corrections, regression verification
and release documentation.

The contributor retains responsibility for reviewing
the AI assistance, understanding the implementation
and ensuring the accuracy of the recorded evidence.

