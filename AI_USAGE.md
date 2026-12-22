# AI Usage Disclosure - Milestone 2

## Tools Used

| Tool | Version / model | Used for |
| --- | --- | --- |
| Claude | Sonnet 5.5 | Debugging, troubleshooting and understanding code. |
| ChatGPT | GPT 5.6 | Debugging, Git troubleshooting and development assistance. |

Claude was used by all four group members. ChatGPT was
used by Naomi and Meron.

## What Was Generated and Where

| File / function | Member | AI-use level | What the tool produced | What we changed | How we verified it |
| --- | --- | --- | --- | --- | --- |
| Shared foundation, Firebase setup and security rules (PRs #12, #13 and #18) | Naomi | 1  | Git commands, debugging suggestions, test drafts and documentation drafts. | Reviewed and updated the suggestions using actual project results. | Ran static analysis, Flutter tests and Firestore emulator tests. |
| Campus map corrections (PR #23) | Naomi | 1  | Help with troubleshooting the location lookup implementation and checking the proposed fixes. | Reviewed and updated the suggestions using actual project results. | Ran repository and widget tests and checked the map workflow on Android. |
| Accessibility and coverage tools (PR #25) | Naomi | 1  | Git commands, debugging suggestions, test drafts and documentation drafts. | Reviewed and updated the suggestions using actual project results. | Ran 42 accessibility tests, large-text checks and the coverage summary tests. |
| Atomic approval tests and submission documents (N4) | Naomi | 1 | Git commands, debugging suggestions, test drafts and documentation drafts. | Reviewed and updated the suggestions using actual project results. | Ran the integrated tests, Firestore rules tests and Git whitespace checks. |
| Nominatim client and Item Details map (PRs #17 and #20) | Solyana | 1 | Claude assistance during development. | Reviewed and updated the suggestions using actual project results. | REST repository tests, map widget tests and static analysis. |
| Drift cache, settings and cached repository (PRs #15, #21 and #24) | Meron | 1 | Claude and ChatGPT assistance during development. | Reviewed and updated the suggestions using actual project results. | Persistence tests, cache regression tests and static analysis. |
| Firebase Authentication, Firestore repositories and provider integration (PRs #14, #19 and #26) | Maryamawit | 1 | Claude assistance during development. | Reviewed and updated the suggestions using actual project results. | Authentication tests, repository tests, flow tests and static analysis. |

## Which Tasks Did We Do Without an Assistant First?

We decided which features to implement for Milestone 2 and
divided the work among the group members.

We worked on our assigned features, discussed implementation
decisions and reviewed changes made by other members.

When we encountered errors or Git issues, we used AI for
help.

We were responsible for writing code,  running the tests, checking the
application, reviewing pull requests and making sure the
final changes worked together.

## Problems Found in AI Output

Some AI suggestions needed changes to fit the existing
project structure.

We also made sure that the documentation did not describe
planned features as completed or local emulator testing as
production verification.

## Individual Declaration

Each member is responsible for understanding and explaining
their own contributions.

The files below are examples of their personally contributed
work during Milestone 2. They are not necessarily all
AI-assisted files. The full contribution lists are recorded
in Appendix A of MILESTONE.md.

### Naomi Kassaye Tuffa

- lib/core/errors/app_exception.dart
- lib/core/router/app_router.dart
- lib/core/widgets/error_retry_view.dart
- lib/core/widgets/loading_view.dart
- lib/features/feed/domain/item_local_data_source.dart
- lib/features/feed/presentation/feed_screen.dart
- lib/features/item_details/data/nominatim_place_repository.dart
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

- lib/features/auth/data/firebase_auth_repository.dart
- lib/features/auth/presentation/providers/auth_providers.dart
- lib/features/feed/data/firestore_item_repository.dart
- lib/features/feed/data/dto/item_dto.dart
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

### Declaration

| Name | I can explain my contributions | I entered no passwords, keys or personal data into an AI tool (yes/no) | Signature |
| --- | --- | --- | --- |
| Naomi Kassaye Tuffa | N1, N2, N3, campus map corrections, S3 and N4 | Yes | Naomi Kassaye Tuffa |
| Solyana Alemseged Zewdie | S1 and S2 | Yes | Solyana Alemseged Zewdie |
| Meron Mulugeta Mehari | Me1, Me2 and Me3 | Yes | Meron Mulugeta Mehari |
| Maryamawit Lemma | M1, M2 and M3 | Yes | Maryamawit Lemma |

Date: 22 December 2026

The Milestone 1 AI usage disclosure remains available
through the original m1 tag.
