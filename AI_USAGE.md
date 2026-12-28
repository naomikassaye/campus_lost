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

## Final accessibility audit — F-S2

**Date:** 27–28 December 2026

**Contributor:** Naomi Kassaye Tuffa

**AI tool:** ChatGPT

AI assistance was used for:

- Designing additional accessibility regression tests.
- Suggesting responsive Wrap-based button layouts.
- Proposing explicit 360dp and 900dp accessibility runs in CI.

### Human verification

Naomi implemented, reviewed and verified the proposed changes.
The initial integrated audit was performed by Solyana,
with follow-up integration support and extended verification
provided by Naomi.

Verification included:

- 42 original accessibility tests passed at 360dp.
- 42 original accessibility tests passed at 900dp.
- 160 extended accessibility tests passed.
- 26 Profile feature tests passed.
- 606 full Flutter tests passed.
- 75.34% line coverage.
- No Flutter static analysis issues.

The results were recorded against correction revision
`1f8330d`. They were obtained through actual local test
execution rather than generated by AI.

Outstanding manual TalkBack, visual and focus-order checks
were explicitly documented rather than reported as completed.

AI suggestions were reviewed and adjusted where necessary.
The contributor remains responsible for the implemented code, test quality and accuracy of the audit documentation.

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

Date: 22 December 2026

The Milestone 1 disclosure remains available through the
original m1 tag.
