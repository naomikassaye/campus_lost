# CampusLost — Milestone 2 and Final Project Report

Sections 1–11 primarily preserve the Milestone 2
implementation, verification evidence and development
process as recorded on 22 December 2026.

Selected sections also contain explicitly identified
final-milestone updates documenting subsequent
implementation changes and contributions.

Historical test results, revision references and
Milestone 2 findings are retained for traceability
and should not be interpreted as verification of the
final integrated release.

## 1. Project information

- Project: CampusLost - University Lost and Found Application
- Milestone: 2 - Data, Backend and Tests
- Verification date: 22 December 2026
- Confirmed submission deadline: 22 December 2026
- Submission tag status at the time of this report: m2 (pending final verification)

### Team members

- Naomi Kassaye Tuffa
- Solyana Alemseged Zewdie
- Meron Mulugeta Mehari
- Maryamawit Lemma

## 2. Implementation status

### Completed

#### Shared foundation

- Retained the feature-first architecture established in Milestone 1.
- Defined repository interfaces for remote data, local storage,
  settings and campus location lookup.
- Added shared error handling, loading, empty and retry widgets.
- Integrated authentication-aware navigation using Riverpod
  and GoRouter.

#### Firebase and remote persistence

- Configured Firebase Authentication and Cloud Firestore on Android.
- Configured the local Authentication and Firestore emulators.
- Implemented registration, login, logout and session restoration.
- Implemented Firestore user profiles and role-based authorization.
- Implemented Firestore repositories and DTOs for items and claims.
- Integrated remote repositories into the application providers.
- Restricted student claim queries to their own identity.
- Implemented application-specific Firestore security rules.
- Verified authorized and unauthorized operations through
  58 automated emulator security tests.

#### Local persistence

- Implemented a Drift/SQLite cache retaining up to 50 item reports.
- Implemented network-failure fallback to cached item reports.
- Implemented SharedPreferences-backed theme persistence.
- Integrated local cache clearing while preserving theme settings
  and remote Firestore records.
- Added mutation-version checks and serialized cache writes to
  prevent stale responses overwriting newer confirmed mutations.

#### REST integration

- Implemented OpenStreetMap Nominatim behind PlaceRepository.
- Implemented Dio requests, DTO mapping and response validation.
- Restricted lookups to three predefined public AAU campuses.
- Added user-initiated lookup, loading, error, empty and retry states.
- Added in-memory lookup caching and OpenStreetMap attribution.
- Verified supported and unsupported locations on an Android emulator.

#### Integrated workflows

- Verified registration and Firestore profile creation.
- Verified reporting, Feed browsing and item details.
- Verified claim submission and duplicate claim prevention.
- Implemented batched claim approval, rejection of retrieved
  competing pending claims and item status synchronization.
- Updated cached item status after confirmed claim approval.
- Verified item return and claimant activity.
- Verified session restoration, theme persistence and offline
  browsing under tested emulator conditions.
- Verified cache clearing and network recovery.

#### Accessibility and release preparation

- Completed the first-pass accessibility audit.
- Added semantic labels and report-type selected-state semantics.
- Added visible selection indicators independent of colour.
- Improved layouts and Feed description readability at larger
  text sizes.
- Verified 42 accessibility regression tests in light and dark
  themes.
- Added the coverage summary utility and six supporting tests.
- Prepared README.md, PRIVACY.md, ACCESSIBILITY.md and RELEASE.md.

### Not yet completed at Milestone 2

The following list preserves the historical Milestone 2
status. See Section 12 for the subsequent implementation
and integrated verification.

- Production Firestore security rules deployment.
- Development and production Android build flavours.
- Cloud image storage and upload.
- Offline report creation and claim synchronization were
  outside the Milestone 2 implementation scope. Local
  report draft creation, persistence and recovery were
  subsequently implemented during the final milestone.
  Automatic offline submission and remote synchronization
  remain unsupported.
- AI-based item matching.
- Server-side duplicate-claim uniqueness has not been established;
  the claim form implements duplicate prevention.
- Full concurrency guarantees for simultaneous claim creation
  and approval beyond the implemented atomic batch.
- Formal account deletion and automatic remote data retention.
- Complete accessibility verification of every screen.
- Physical-device verification and production release signing.
- Final APK distribution.

## 3. Completion of the Milestone 1 improvement

In Milestone 1, the team committed to replacing the in-memory
repository implementations with persistent storage while
retaining the existing repository interfaces.

This improvement has been implemented for the integrated Android
application through Firebase Authentication, Cloud Firestore,
Drift/SQLite and SharedPreferences.

Persistence, session restoration, offline browsing and local
cache management were verified during integrated testing.

In-memory implementations remain available for automated tests
and development on platforms without Firebase configuration.

## 4. Individual contributions and pull requests

### Pull requests authored — Milestone 2

| Member | Work packages | Authored PRs |
| --- | --- | --- |
| Naomi Kassaye Tuffa | N1, N2, N3, campus map corrections, S3, N4 | #12, #13, #18, #23, #25; N4 submission PR |
| Maryamawit Lemma | M1, M2, M3 | #14, #19, #26 |
| Meron Mulugeta Mehari | Me1, Me2, Me3 | #15, #21, #24 |
| Solyana Alemseged Zewdie | S1, S2 | #17, #20 |

### Final milestone contribution update — F-S3

F-S3 was originally assigned to Solyana Alemseged Zewdie
in the final milestone plan.

On 27 December 2026, during a team meeting on Telegram,
the team agreed to reassign F-S3 to Naomi Kassaye Tuffa.

Naomi conducted the usability testing sessions,
implemented the improvements in PR #44 and prepared
the testing evidence in PR #45.

The original allocation is retained for historical
accuracy, while the final contribution records reflect
the actual work completed.

| Contribution | Author | Evidence |
| --- | --- | --- |
| Moderated usability sessions with two volunteers | Naomi Kassaye Tuffa | `USER_TEST.md` |
| Other item category and password requirement guidance | Naomi Kassaye Tuffa | PR #44 |
| Participant retesting and final usability documentation | Naomi Kassaye Tuffa | PR #45 |

PR #44 was merged at revision
`8b3674ca6fe1d7b40335ff7853ceb0ce7d7a19e1`.

Two improvements were implemented and successfully retested.
The second usability session identified an image-selection
freeze and a theme discoverability issue.

Successful draft recovery was verified, but a permanent fix
for the freeze and the proposed theme improvement remain
outstanding.

Full testing evidence, participant feedback, revision
references and limitations are documented in `USER_TEST.md`.

AI assistance is disclosed in `AI_USAGE.md`.

### Naomi Kassaye Tuffa

- N1: Shared repository contracts, error handling, reusable
  async-state widgets and supporting tests.
- N2: Firebase configuration, Android setup and emulator
  infrastructure.
- N3: Firestore security rules, security tests and privacy
  documentation.
- Campus map review fixes: approved-campus lookup restrictions,
  retry-flow coverage and documentation corrections.
- S3: Accessibility audit, screen fixes, accessibility tests,
  release checklist and coverage summary tooling.
- N4: Atomic approval and rollback security tests, final
  integration verification and submission documentation.
- F-S3: Moderated usability testing with two volunteers,
  implementation of user-testing improvements, participant
  retesting and preparation of the final usability evidence
  (PRs #44 and #45).

### Maryamawit Lemma

- M1: Firebase Authentication repository, profile recovery
  and authentication tests.
- M2: Firestore item and claim repositories, DTOs, helpers
  and repository tests.
- M3: Firebase provider wiring, role-specific queries, UI
  async states and integrated flow tests.
- Implemented batched claim approval and addressed review
  feedback on cached item status synchronization.

### Meron Mulugeta Mehari

- Me1: Drift database, item cache schema, local data source
  and persistence tests.
- Me2: SharedPreferences settings, theme persistence and
  cache maintenance.
- Me3: Cached item repository, offline fallback, native
  database integration and regression tests.
- Addressed cache failures and stale-response concurrency
  findings raised during peer review.

### Solyana Alemseged Zewdie

- S1: Nominatim REST client, response DTO, repository
  implementation and validation tests.
- S2: Item Details campus location section, lookup
  provider and widget tests.
- Addressed initial map review feedback.

The individual source-file contribution lists are provided
in Appendix A. Shared files may appear under multiple members
where each made their own modifications.

## 5. Peer review and repository hygiene

### Merge records — Milestone 2

| PR | Author | Merged by | Scope |
| --- | --- | --- | --- |
| #12 | Naomi | Maryamawit | Shared foundation |
| #13 | Naomi | Maryamawit | Firebase bootstrap |
| #14 | Maryamawit | Naomi | Firebase Authentication |
| #15 | Meron | Naomi | Drift cache |
| #17 | Solyana | Meron | Nominatim REST client |
| #18 | Naomi | Meron | Security rules and privacy |
| #19 | Maryamawit | Meron | Firestore repositories |
| #20 | Solyana | Solyana | Item Details map |
| #21 | Meron | Solyana | Settings and cache maintenance |
| #23 | Naomi | Maryamawit | Campus map review corrections |
| #24 | Meron | Maryamawit | Cached item repository |
| #25 | Naomi | Meron | Accessibility and release preparation |
| #26 | Maryamawit | Naomi | Firebase repository wiring and asynchronous UI states |

### Reviewer contributions — Milestone 2

| Member | Reviewed PRs | Evidence |
| --- | --- | --- |
| Naomi | #14, #15, #20, #24, #26 | GitHub review records for #14, #15 and #26; map and cache review testing |
| Maryamawit | #24 | Independent test verification and approval recorded in PR comment |
| Meron | #17, #18, #19, #25 | Team-confirmed peer reviews and GitHub merge records |
| Solyana | #21 | Team-confirmed peer review and GitHub merge record |

Team-confirmed reviews are distinguished from formal GitHub
review submissions. A merge record alone is not treated as
proof of a formal approval.

Every team member authored merged work and participated in
reviewing another member's contribution.

### Review findings addressed

- Campus map requests were restricted to approved public campus
  identifiers instead of sending private free-text locations.
- Cache write failures no longer invalidate successful remote
  operations.
- Stale list and detail fetches cannot overwrite newer locally
  confirmed mutations in the tested scenarios.
- Claim approval was converted to a batched remote operation.
- Confirmed claim approval now updates the local item cache.
- Accessibility tests were strengthened to exercise selected
  states, checkmarks, enlarged descriptions and form controls.
- Firestore batch approval and rollback were verified through
  additional emulator security tests.

### Repository process exception

PR #20 was accidentally merged by its author before the intended
review was complete. The team subsequently reviewed the changes
and corrected the identified problems through PR #23.

This exception is recorded rather than claiming that every PR
followed the required review process without deviation.

The remaining Milestone 2 implementation PRs listed above were
merged by non-authors. The team used feature branches and merge
commits.

The Milestone 1 tag remains unchanged at:

    1ab07cb476edb0c1c55fe8971bf06890f6e61b95

## 6. Differences from the original proposal

| Proposed design | Milestone 2 implementation |
| --- | --- |
| Cloud image storage | Item photographs remain device-local; cloud upload is deferred because of billing and scope constraints. |
| Custodian authorization through Auth custom claims | Custodian roles are stored in protected Firestore user profiles and assigned administratively. |
| Campus location IDs and stored coordinates | Reports retain location text; supported campuses are resolved through approved public Nominatim object IDs. |
| Claim proofText field | Claims store a claimant message in the implemented Firestore data model. |
| General location lookup | Only three predefined public AAU campuses are supported to minimize external disclosure. |
| Full offline synchronization | Milestone 2 implemented read-through item caching and offline browsing. The final milestone added local report draft persistence and recovery. Restored drafts can be submitted manually after reconnecting; automatic offline submission and remote synchronization remain unsupported. |
| Original team task allocation | Work packages were adjusted, including Naomi taking responsibility for S3. |

AI-based item matching is not yet implemented.

## 7. Automated verification

### Verification environment

- Flutter 3.47.7
- Dart 3.13.5
- Android Studio Medium Phone emulator
- Android 17 / API 37
- Firebase Emulator Suite
- Firebase CLI 15.40.0

Integrated verification was performed on 22 December 2026
using the N4 branch based on main commit f0d0be2, including
the atomic Firestore rules tests committed in 24408e9.

### Static analysis

Command:

    flutter analyze --fatal-infos --no-pub

Output:

    Analyzing campus_lost...
    No issues found! (ran in 9.6s)

### Flutter tests and coverage

Command:

    flutter test --coverage --no-pub

Output:

    01:10 +279: All tests passed!

Coverage command:

    dart run tool/coverage_summary.dart

Output:

    Coverage summary
    Lines found: 2364
    Lines hit: 1848
    Line coverage: 78.17%

The 279 Flutter tests include 42 accessibility tests and six
coverage-tool tests.

### Firestore security tests

Commands:

    npm.cmd --prefix tool/firestore_rules_tests ci

    firebase emulators:exec --only firestore --project demo-campuslost "npm.cmd --prefix tool/firestore_rules_tests test"

Final summary:

    tests 58
    suites 0
    pass 58
    fail 0
    cancelled 0
    skipped 0
    todo 0
    Script exited successfully (code 0)

Permission-denied messages during negative security tests
are expected. The tests use isolated synthetic emulator data.

The Firestore security tests are separate from the Flutter
test suite.

### Test coverage areas

- Authentication and session recovery.
- Firestore item and claim repositories.
- DTO mapping and backend error handling.
- Drift persistence and cache limits.
- Stale-response protection and offline fallback.
- Theme persistence and cache maintenance.
- Nominatim response validation and retry behaviour.
- Student claim submission and custodian approval flows.
- Authorization and atomic batch rollback.
- Accessibility guidelines and large-text regressions.

### Clean-clone verification

A fresh GitHub clone of commit d5d7804 was verified on
22 December 2026 using the documented setup instructions.

- Flutter 3.47.7 and Dart 3.13.5.
- Dependency installation: successful.
- Android application build and launch: successful.
- Static analysis: no issues found (91.2 seconds).
- Flutter tests: 279 passed (57 seconds).
- Firestore rules tests: 58 passed, zero failures and skips.
- Lines found: 2364.
- Lines hit: 1849.
- Line coverage: 78.21%.

Coverage differed by one executed line between the original
integrated run and the clean-clone run. Both runs passed all
tests. Changes after d5d7804 in this PR are documentation only.

## 8. Manual integration verification

The following checks were completed using the Android emulator
and local Firebase backend.

| Scenario | Result |
| --- | --- |
| Registration and sign-in | Passed |
| Firestore profile creation | Passed |
| Item reporting and Feed integration | Passed |
| Item details and campus lookup | Passed |
| Claim submission and pending status | Passed |
| Duplicate claim prevention | Passed |
| Custodian approval | Passed |
| Item status synchronization | Passed |
| Item return and claimant activity | Passed |
| Session restoration after hot restart | Passed |
| Theme persistence after hot restart | Passed |
| Offline browsing under tested emulator conditions | Passed |
| Clearing local cache | Passed |
| Remote record and theme preservation | Passed |
| Network recovery and item reload | Passed |

Accessibility widget tests and earlier manual large-text
checks are documented separately in ACCESSIBILITY.md.

These development tests do not establish production backend
deployment, final release signing or complete accessibility
coverage of all application screens.

## 9. Group self-assessment

The self-assessment follows the Milestone 2 mini-rubric.

| Criterion | Maximum | Current verified score | Evidence |
| --- | --- | --- | --- |
| Local persistence correct across restarts | 2 | 2 | Drift persistence tests, cached item browsing, theme restoration and cache maintenance verified. |
| REST and Firebase behind interfaces with loading and error states | 2 | 2 | Repository interfaces, implementations, test doubles and async states are integrated and tested. |
| Data-layer and flow tests passing | 2 | 2 | 279 Flutter tests and 58 Firestore rules tests passed, with 78.21% line coverage in the clean checkout and clean analysis. |
| README setup works from a clean clone | 1 | 1 | Verified dependency installation, analysis, tests and Android launch from a fresh GitHub clone. |

Group self-score: 7/7.

The individual oral check is worth three additional points
and is assessed by the TA. The team does not award itself
these points.

## 10. One improvement before the final milestone

The team will improve network-failure handling during report
submission by providing clearer offline feedback and an
explicit retry path that preserves the entered report
information.

The subsequent final milestone implementation supports
local report draft persistence and recovery.

Users can enter and save report information while offline,
restore saved drafts after application reinitialization
and manually submit them when connectivity is restored.

Automatic offline submission, background report
synchronization and offline claim synchronization
remain unsupported.

## 11. Final submission procedure

- Complete the submission documentation and AI-use declarations.
- Obtain non-author review of the N4 pull request.
- README setup verified from a clean clone at d5d7804.
- Re-run static analysis, Flutter tests, coverage reporting
  and Firestore rules tests against the final integrated code.
- Confirm the final recorded test counts.
- Confirm that the existing m1 tag has not changed.
- Create and push m2 only after verification succeeds.

The original integrated and clean-clone results are recorded
separately in Section 7. Subsequent changes within the original
Milestone 2 submission PR after d5d7804 were documentation only.
The checklist above records the planned Milestone 2 verification
and tagging procedure at that time.

## 12. Final project implementation and verification

**Final milestone report date:** 30 December 2026

This section records final-milestone implementation and
verification separately from the historical Milestone 2
results in Sections 1–11.

### 12.1 User story completion

| Story | Priority | Implementation | Integration evidence |
| --- | --- | --- | --- |
| 1 — University email authentication | Must | Registration, sign-in, email verification, session restoration and university account restrictions | `integration_test/auth_test.dart` |
| 2 — Found report with photo, AI category suggestion and handover point | Must | Report form, image picker, photo upload, consent-based image labelling and handover information | `integration_test/ai_found_report_test.dart` |
| 3 — Lost item report | Should | Lost-report creation with item description and optional photo | `integration_test/lost_report_test.dart` |
| 4 — I found this and possible match | Should | Linked Found reports, matching reference and owner-facing possible-match indication | `integration_test/found_match_test.dart` |
| 5 — Search, filters and campus location | Must | Feed search, category and campus filtering, item details and campus REST lookup | `integration_test/search_map_test.dart` |
| 6 — Private claims and status tracking | Must | Private claim submission, duplicate restrictions and claimant activity | `integration_test/claim_workflow_test.dart` |
| 7 — Custodian receipt, review and return | Must | Receipt confirmation, approval, rejection and returned-item transitions | `integration_test/claim_workflow_test.dart` |
| 8 — Offline browsing and drafts | Must | Cached Feed, persistent local drafts and photo recovery, manual submission after reconnection | `integration_test/offline_workflow_test.dart` |

All eight user stories have corresponding implementation
and device integration coverage.

Production availability is distinguished from development
emulator verification. The production Storage billing
restriction affects Story 2 and other workflows requiring
photo uploads.

### 12.2 Verification limitations

- Production email verification delivery must be confirmed;
  the approved production Firestore rules still require
  deployment and verification.
- Production Cloud Storage access is unavailable under
  the selected Spark billing configuration.
- Local offline draft creation, persistence and recovery
  are implemented; automatic offline submission and
  background synchronization remain unsupported.
- Full Android process-death recovery has not been
  independently established by the Story 8 integration test.
- Legacy claim migration limitations are documented in
  `docs/F-M4_MIGRATION.md`.
- Unresolved usability findings, including the observed
  image-selection freeze and theme discoverability issue,
  are documented in `USER_TEST.md`.
- The offline integration scenario disables Firestore
  connectivity, rather than disconnecting the whole device.
- Final-tag CI, publication of the signed APK, secure
  signing-key backup confirmation and physical-device
  verification remain outstanding.
- Final integrated verification and signed production
  release evidence are recorded separately from earlier
  development and peer-review results.

### 12.3 Final milestone individual contributions

| Member | Authored pull requests | Main contributions |
| --- | --- | --- |
| Naomi Kassaye Tuffa | #28, #29, #33, #43, #44, #45, #47, #48 | CI, Android flavours, camera and photo uploads, architecture decisions, presentation planning, usability improvements, user testing, production signing and Story 8 integration verification |
| Maryamawit Lemma | #30, #34, #40, #46 | On-device image classifier, AI consent and category suggestion, development REST environment, authentication, claim authorization, custodian workflow and integration testing |
| Meron Mulugeta Mehari | #32, #37, #41, #42 | Cache reliability, persistent offline drafts, failure-path regression testing and possible-match workflow |
| Solyana Alemseged Zewdie | #31, #39 | Application branding, Android branding integration and accessibility audit |

F-S3 usability testing was reassigned from Solyana to
Naomi by team agreement on 27 December 2026, as
documented in Section 4.

The original implementation history and individual
commits remain preserved through the repository's
pull requests and merge commits.

Detailed AI-assisted contributions are disclosed in
`AI_USAGE.md`.

### 12.4 Final milestone peer-review evidence

The following records distinguish formal GitHub review
submissions from discussion-based review activity observed
during the final milestone.

| Reviewer | Pull requests reviewed | Recorded activity |
| --- | --- | --- |
| Naomi Kassaye Tuffa | #30, #31, #32, #40 | Approvals and requested changes |
| Maryamawit Lemma | #28, #29, #31 | Approvals and requested changes |
| Meron Mulugeta Mehari | #33 | Review comments |
| Solyana Alemseged Zewdie | Pending confirmation | Formal review evidence requires confirmation |

Some pull requests also received review feedback
through discussion and team communication.

A merge alone is not treated as evidence of formal
approval. Where formal review records are absent,
additional team-confirmed review evidence must be
identified separately.

PRs #45, #47 and #48 were merged by Maryamawit,
rather than by their author.

Formal approvals are available for PRs #28 and #29.
Other pull requests may contain review discussions
in conversation comments rather than formal GitHub
review submissions.

The absence of a formal approval is recorded
transparently. Merge authorship alone is not
considered proof of peer review.

Meron additionally reviewed PR #34 through a GitHub
conversation comment, reporting independent static
analysis and 350 passing Flutter tests before approving.

Naomi documented extended accessibility verification
and corrections in the PR #39 discussion, including
responsive layouts, text scaling, theme coverage and
authenticated-screen accessibility testing.

Discussion-based review and verification evidence is
distinguished from formal GitHub review submissions.

Naomi formally approved PR #46 after reviewing university
email verification, security enforcement, cross-PR
integration corrections, test evidence and AI disclosures.

### 12.5 Final project rubric self-assessment

The official 100-point rubric awards points according to
(level / 4) × the area's maximum. Every criterion for an
awarded level must be met.

The following is a provisional **target self-assessment**,
not a confirmed score. Level 4 entries remain conditional
where a criterion has not yet been confirmed. Testing and
Release in particular cannot be finalized before final-tag
CI and release publication.

| Area | Maximum | Proposed level | Proposed points | Evidence and remaining checks |
| --- | ---: | ---: | ---: | --- |
| Functionality | 20 | 4 | 20 | All eight stories have passing development integration coverage; confirm all required empty, offline and invalid-input states and account for the unresolved image-selection freeze and production service restrictions. |
| Architecture and code quality | 15 | 4 | 15 | Feature-first folders, Riverpod, immutable Freezed models, repository interfaces and clean analysis support Level 4; confirm every repository has an interface and widgets contain no business logic. |
| Data and backend | 15 | 4 | 15 | Drift and SharedPreferences persistence, interface-backed REST and Firebase sources, screen-state tests and 111 passing Firestore rules tests support Level 4; confirm all required screen states and the final tracked-file credential review. |
| Testing | 15 | 4 | 15 | 743 Flutter tests, 77.90% coverage, seven device suites covering eight stories and failure-path and screen-state tests support Level 4; confirm exhaustive repository and screen coverage and green CI on the final tag. |
| Device feature | 5 | 4 | 5 | Camera and gallery are implemented behind a service interface with fake-based tests; confirm distinct handling of every permission outcome. |
| AI feature | 5 | 4 | 5 | On-device category suggestions provide consent, disclosure, slow/error handling, confirmation and manual override, with fake-service tests and AI_FEATURE.md. |
| User experience and accessibility | 10 | 4 | 10 | Responsive 360dp/900dp tests, theme and contrast checks, semantics labels and usability improvements support Level 4; confirm the complete icon-only label and layout requirements. |
| Documentation | 5 | 4 | 5 | README setup steps, screenshots and architecture diagram, five documented decisions and individual AI-use disclosures support Level 4; check all generated-file disclosures before submission. |
| Process | 5 | 2 | 2.5 | All members authored merged work, but complete peer-review evidence is not established for all required milestone contributions. |
| Release | 5 | 4 | 5 | Separate flavours, branding, versioning, privacy documentation and a verified signed production APK support Level 4; confirm the release asset is attached to the final tag and the data-safety table matches the app. |
| **Total** | **100** | | **97.5** | **Conditional target; not a verified final score.** |

Functionality evidence is based on the Android development
workflow against local emulators. The production backend
restrictions and unresolved usability findings must be
considered when awarding the final Functionality level.
A successful emulator test run does not establish that
every rubric requirement has been satisfied.

Before tagging, the team must confirm the outstanding rubric
criteria and adjust any proposed level that is not supported.
The testing and release assessments remain conditional on
the CI result and signed artifact publication. The instructor
determines the awarded mark.

### 12.6 Independent integrated verification

On 30 December 2026, Naomi Kassaye Tuffa independently
verified the integrated application using a separate
repository clone after the final feature pull requests
(#45, #46, #47 and #48) were merged.

**Tested revision:** `654d68b3bf6ff6d31d152ded442e00744ba69c87`

**Environment:** Windows, Flutter 3.47.7, Dart 3.13.5
and local Firebase emulators using `demo-campuslost`.

| Verification | Result |
| --- | --- |
| Dependency resolution | Successful |
| Flutter static analysis | No issues found |
| Flutter automated tests | 743 passed, 0 failed |
| Lines covered | 3,133 of 4,022 |
| Line coverage | 77.90% |
| Firestore security rules tests | 111 passed, 0 failed, 0 skipped |
| Storage security rules tests | 6 passed, 0 failed, 0 skipped |
| Android device integration suites | 7 passed, 0 failed |
| Integrated signed production APK | Built, signature-verified, installed and launched successfully on Android emulator |
| Final submission revision and final-tag CI | Pending verification |
| Publication of verified APK | Pending |

The Android integration run completed successfully with
exit code 0. An ADB uninstall failure occurred during the
run, which continued to completion. The run also reported
a Drift multiple database instance warning and a SQLite
cache-clearing failure during Story 4. These did not fail
the test but require follow-up investigation.

The independently obtained Flutter and Firebase security
test results match the verification results previously
reported by Maryamawit in the F-M4 contribution disclosure.

These results exceed the required 60% line coverage
threshold by 17.90 percentage points.

The recorded results apply to the tested integrated
revision and do not automatically establish verification
of subsequent changes or the final submission tag.

### 12.7 Integrated signed production APK and submission status

The first integrated production APK build failed because a
generated Android plugin registrant referenced the integration
test plugin. A clean rebuild with dependency resolution
enabled completed successfully without application
source-code changes.

| Release check | Result |
| --- | --- |
| Source revision | `654d68b3bf6ff6d31d152ded442e00744ba69c87` |
| Build | Production release, 94.8 MB |
| Application ID | `et.edu.aau.campuslost` |
| Version | 1.0.0 (version code 1) |
| APK signature | Verified, APK Signature Scheme v2; RSA 2048-bit |
| Android emulator installation | Successful |
| Startup | Expected app screen visually confirmed |
| Preserved artifact | `CampusLost-1.0.0-production-release.apk` |
| Artifact SHA-256 | `EC7503FC0D9CB75D51A930E9C2126B6E09187719B0F3FF1B07FFCF1423431056` |

The preserved copy has the same SHA-256 checksum as the
built artifact. This is evidence of successful signed
release packaging, installation and startup, not complete
production workflow verification.

Remaining coursework submission tasks:

- Confirm application build inputs match the verified
  revision or repeat affected checks and rebuild if needed.
- Complete documentation and rubric review.
- Verify final submission CI and preserve the existing
  `m1` and `m2` tags.
- Confirm secure signing-key backup and authorized access.
- Publish the verified APK and its checksum with the
  `final` GitHub release and verify final-tag CI.

Production deployment and end-to-end production service
availability are assessed separately in `RELEASE.md`.

## Appendix A. Individual file contributions

The original Milestone 2 lists are derived from non-merge
commits between m1 and the N4 development branch. They identify
files changed by each member's own commits, not exclusive
ownership. Generated files and dependency locks are listed
separately from manually edited source files. Later F-S3
contributions are identified in a separate, non-exhaustive
list under Naomi's name.

### Naomi Kassaye Tuffa

- .firebaserc
- ACCESSIBILITY.md
- android/app/build.gradle.kts
- android/app/src/debug/AndroidManifest.xml
- android/app/src/main/AndroidManifest.xml
- android/app/src/main/kotlin/et/edu/aau/campuslost/MainActivity.kt
- android/settings.gradle.kts
- firebase.json
- firestore.rules
- lib/core/errors/app_exception.dart
- lib/core/router/app_router.dart
- lib/core/router/app_routes.dart
- lib/core/widgets/empty_view.dart
- lib/core/widgets/error_retry_view.dart
- lib/core/widgets/loading_view.dart
- lib/core/widgets/splash_screen.dart
- lib/features/auth/data/in_memory_auth_repository.dart
- lib/features/auth/domain/auth_repository.dart
- lib/features/auth/presentation/login_screen.dart
- lib/features/auth/presentation/providers/auth_providers.dart
- lib/features/feed/data/in_memory_item_local_data_source.dart
- lib/features/feed/domain/item_local_data_source.dart
- lib/features/feed/presentation/feed_screen.dart
- lib/features/item_details/data/fake_place_repository.dart
- lib/features/item_details/data/nominatim_place_repository.dart
- lib/features/item_details/data/services/nominatim_service.dart
- lib/features/item_details/domain/place_location.dart
- lib/features/item_details/domain/place_repository.dart
- lib/features/item_details/presentation/place_lookup_provider.dart
- lib/features/item_details/presentation/place_section.dart
- lib/features/profile/data/in_memory_settings_repository.dart
- lib/features/profile/domain/settings_repository.dart
- lib/features/report_item/presentation/widgets/item_information_form.dart
- lib/features/report_item/presentation/widgets/report_type_selector.dart
- lib/main.dart
- PRIVACY.md
- pubspec.yaml
- README.md
- RELEASE.md
- test/accessibility/screen_accessibility_test.dart
- test/core/errors/describe_failure_test.dart
- test/core/router/app_router_flow_test.dart
- test/core/router/auth_redirect_test.dart
- test/core/widgets/shared_widgets_test.dart
- test/features/auth/auth_form_test.dart
- test/features/auth/auth_test.dart
- test/features/auth/in_memory_auth_repository_test.dart
- test/features/feed/in_memory_item_local_data_source_test.dart
- test/features/item_details/data/nominatim_place_repository_test.dart
- test/features/item_details/presentation/place_section_test.dart
- test/features/profile/in_memory_settings_repository_test.dart
- test/features/profile/profile_screen_test.dart
- test/flows/item_details_map_retry_test.dart
- test/tool/coverage_summary_test.dart
- tool/coverage_summary.dart
- tool/firestore_rules_tests/.gitignore
- tool/firestore_rules_tests/firestore.rules.test.mjs
- tool/firestore_rules_tests/package.json


Selected final milestone contributions — F-S3 (PRs #44 and #45):

- USER_TEST.md
- AI_USAGE.md
- MILESTONE.md
- README.md
- RELEASE.md
- firestore.rules
- lib/features/report_item/domain/models/report_item_enums.dart
- lib/features/auth/presentation/widgets/auth_form.dart
- test/features/auth/auth_form_test.dart
- test/features/image_labelling/category_suggestion_test.dart
- test/features/report_item/report_draft_local_data_source_test.dart
- test/features/report_item/report_draft_recovery_test.dart
- tool/firestore_rules_tests/firestore.rules.test.mjs

Generated or tooling-maintained files:

- android/app/google-services.json
- lib/features/item_details/domain/place_location.freezed.dart
- lib/firebase_options.dart
- linux/flutter/generated_plugin_registrant.cc
- linux/flutter/generated_plugins.cmake
- macos/Flutter/GeneratedPluginRegistrant.swift
- pubspec.lock
- tool/firestore_rules_tests/package-lock.json
- windows/flutter/generated_plugin_registrant.cc
- windows/flutter/generated_plugins.cmake

### Maryamawit Lemma

- lib/core/firebase/firebase_enabled_provider.dart
- lib/core/firebase/firestore_helpers.dart
- lib/features/auth/data/firebase_auth_repository.dart
- lib/features/auth/presentation/providers/auth_providers.dart
- lib/features/claim/data/dto/claim_dto.dart
- lib/features/claim/data/firestore_claim_repository.dart
- lib/features/claim/data/in_memory_claim_repository.dart
- lib/features/claim/domain/claim_repository.dart
- lib/features/claim/presentation/claim_form_screen.dart
- lib/features/claim/presentation/providers/claims_provider.dart
- lib/features/feed/data/cached_item_repository.dart
- lib/features/feed/data/dto/item_dto.dart
- lib/features/feed/data/firestore_item_repository.dart
- lib/features/feed/presentation/feed_screen.dart
- lib/features/feed/presentation/providers/items_provider.dart
- lib/features/item_details/presentation/item_details_screen.dart
- lib/features/my_activity/presentation/my_activity_screen.dart
- lib/features/review_claims/presentation/providers/review_claims_providers.dart
- lib/features/review_claims/presentation/review_claims_screen.dart
- test/core/firebase/firestore_helpers_test.dart
- test/features/auth/auth_session_test.dart
- test/features/auth/firebase_auth_repository_test.dart
- test/features/claim/approval_cache_review_test.dart
- test/features/claim/claim_form_screen_test.dart
- test/features/claim/claims_provider_test.dart
- test/features/claim/data/firestore_claim_repository_test.dart
- test/features/feed/data/firestore_item_repository_test.dart
- test/features/feed/items_notifier_test.dart
- test/features/review_claims/review_claims_test.dart
- test/flows/cached_feed_offline_test.dart
- test/flows/custodian_approves_claim_test.dart
- test/flows/student_submits_claim_test.dart

### Meron Mulugeta Mehari

- lib/core/theme/theme_mode_provider.dart
- lib/features/feed/data/cached_item_repository.dart
- lib/features/feed/data/local/app_database.dart
- lib/features/feed/data/local/cached_items.dart
- lib/features/feed/data/local/drift_item_local_data_source.dart
- lib/features/feed/data/local/item_local_data_source_factory.dart
- lib/features/feed/data/local/item_local_data_source_factory_io.dart
- lib/features/feed/data/local/item_local_data_source_factory_stub.dart
- lib/features/feed/presentation/providers/items_provider.dart
- lib/features/profile/data/combined_cache_maintenance.dart
- lib/features/profile/data/shared_preferences_cache_maintenance.dart
- lib/features/profile/data/shared_preferences_settings_repository.dart
- lib/features/profile/presentation/providers/profile_providers.dart
- lib/main.dart
- test/features/feed/cached_item_repository_test.dart
- test/features/feed/drift_item_local_data_source_test.dart
- test/features/profile/combined_cache_maintenance_test.dart
- test/features/profile/shared_preferences_repositories_test.dart
- test/features/profile/theme_mode_provider_test.dart
- test/flows/cached_feed_offline_test.dart

Generated or tooling-maintained files:

- lib/features/feed/data/local/app_database.g.dart

### Solyana Alemseged Zewdie

- lib/features/item_details/data/fake_place_repository.dart
- lib/features/item_details/data/models/nominatim_place_dto.dart
- lib/features/item_details/data/nominatim_place_repository.dart
- lib/features/item_details/data/services/nominatim_service.dart
- lib/features/item_details/domain/place_repository.dart
- lib/features/item_details/presentation/item_details_screen.dart
- lib/features/item_details/presentation/place_lookup_provider.dart
- lib/features/item_details/presentation/place_section.dart
- test/features/item_details/data/nominatim_place_repository_test.dart
- test/features/item_details/presentation/place_section_test.dart


## Appendix B. Final milestone contribution — F-N4

### Naomi Kassaye Tuffa

**Pull request:** #47

**Scope:** Production readiness, Android release signing,
photo-reference security enforcement and release verification.

### Contributions

- Configured a dedicated Android release signing key.
- Removed debug signing from production release builds
  and separated development and production signing configurations.
- Protected private signing files from accidental commits.
- Added explicit production signing validation.
- Built, installed and verified the initial signed APK.
- Strengthened Firestore photo-reference validation.
- Added regression tests for mandatory Found-report
  photos, reference ownership and legacy compatibility.
- Verified Firestore and Storage security rules using
  local emulators.
- Reviewed the merged production Android manifest.
- Integrated completed final milestone features and
  recorded regression verification results.
- Documented production backend and billing limitations.

### Individual file contributions

- `.gitignore`
- `android/app/build.gradle.kts`
- `firestore.rules`
- `tool/firestore_rules_tests/firestore.rules.test.mjs`
- `RELEASE.md`
- `AI_USAGE.md`
- `MILESTONE.md`

These files represent contributions to F-N4, not exclusive
ownership of shared application files.

### Verification evidence

Pre-final-integration revision: `213c50c`.

- Flutter tests: 685 passed.
- Line coverage: 76.70%.
- Firestore security rules tests: 86 passed.
- Storage security rules tests: 4 passed.
- Static analysis: no issues.
- GitHub CI: all three checks passed.
- Story 4 Android device integration: passed.

The initial signed release candidate was successfully
verified and installed.

Section 12 records the subsequent integrated regression
and signed APK verification. Production backend deployment,
Storage provisioning, secure signing-key backup confirmation
and final release publication remain outstanding.

Detailed evidence is maintained in `RELEASE.md`.
AI assistance is disclosed in `AI_USAGE.md`.
