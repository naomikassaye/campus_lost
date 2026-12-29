
# CampusLost — User Testing Report

## 1. Purpose

The purpose of the usability evaluation was to determine
whether first-time users could independently complete the
main CampusLost workflows, identify usability problems and
evaluate targeted improvements before final submission.

Two volunteers participated in moderated usability sessions
conducted on 28 and 29 December 2026.

## 2. Participants and testing environment

| Field | Session 1 | Session 2 |
|---|---|---|
| Participant | P01 — anonymized volunteer | P02 — anonymized volunteer |
| Date | 28 December 2026 | 29 December 2026 |
| Moderator | Naomi Kassaye Tuffa | Naomi Kassaye Tuffa |
| Application revision | `c939066` | `b2bac8e` |
| Platform | Android 17 emulator, API 37 | Android 17 emulator, API 37 |
| Application flavour | Development | Development |
| Testing method | Moderated usability testing | Moderated usability testing |
| Session duration | Approximately 7 minutes | Approximately 10 minutes, including an application freeze |
| Consent | Agreed to anonymous documentation | Agreed to anonymous documentation |
| Backend | Firebase emulator environment | Firebase emulator environment |

Participants were recruited through convenience sampling.

Participant identifiers are anonymized. No participant
credentials or production records are included in this report.

### Tested application scope

The initial revision, `c939066`, included the existing
authentication, Feed, item reporting, claiming, Profile,
local caching and offline draft workflows.

The second session used revision `b2bac8e`, which included
the Other category, registration password guidance and
subsequent peer-review corrections from PR #44.

Neither session represents verification of the complete
final integrated production release.

## 3. Session 1 — Initial usability evaluation

### 3.1 Tasks and results

| Task | Result | Assistance required |
|---|---|---|
| Find the scientific calculator report and inspect its details | Completed | None |
| Submit a claim for the black USB-C charger and check its status | Completed | None |
| Create a Found report for a set of keys | Completed | None |
| Change the application to dark mode and return to the Feed | Completed | None |

P01 independently completed all four assigned tasks, giving
a task completion rate of 100% for this session.

The session lasted approximately seven minutes. Individual
task completion times were not recorded.

### 3.2 Participant feedback

| Question | Response |
|---|---|
| Was the application easy to navigate? | Yes |
| Which task was the most difficult? | Reporting an item, comparatively |
| Was anything missing or unclear? | No |
| What would you improve? | All is good |
| Would you use CampusLost if you lost something on campus? | Yes |

The participant also asked whether password security and
validation were implemented and whether additional item
categories were available.

No task failure was observed during the initial session.

The password enquiry and category request were treated as
opportunities for improving requirement transparency and
functional coverage rather than as demonstrated task failures.

## 4. Session 2 — Follow-up usability evaluation

The second session evaluated the updated registration and
reporting workflows and provided additional evidence about
draft recovery, item filtering and navigation.

### 4.1 Tasks and results

| Task | Result | Assistance required |
|---|---|---|
| Register an account and observe password guidance | Completed | No assistance reported |
| Find the scientific calculator report | Completed | No assistance reported |
| Create and submit a Found report with an image | Completed after application restart | Moderator intervention |
| Recover the interrupted report draft and selected image | Successful | Moderator restarted the application |
| Locate the submitted report using the Other category filter | Completed | No assistance reported |
| Check claim status | Completed | No assistance reported |
| Submit a new claim | Not confirmed | Not recorded |
| Complete the custodian review workflow | Not completed | Not recorded |
| Locate the theme selector | Completed after searching | None |

During image selection, the application became unresponsive
for approximately four minutes after the participant selected
an image from the gallery.

An attempted Flutter restart did not resolve the problem.
The Android emulator remained responsive outside CampusLost.

The moderator force-stopped and relaunched the development
application. The saved report draft and selected image were
successfully restored.

The participant subsequently submitted the report and
located it using the Other category filter.

The participant initially searched for the theme selector
on the Feed screen. After spending additional time searching,
the participant independently located it in Profile.

The complete session lasted approximately ten minutes,
including the interruption.

A separate percentage-based task completion rate is not
reported because some tasks were not completed or their
results were not fully recorded.

### 4.2 Participant feedback

| Question | Response |
|---|---|
| Which task was the easiest? | Creating an item report, apart from the application freeze |
| Which task was the most difficult? | Finding the theme selector |
| What would you improve? | Make the theme selector accessible from the Feed |
| Would you use CampusLost on campus? | Yes |

## 5. Findings and proposed improvements

### UT-01 — Password requirement transparency

- Source: P01.
- Classification: User enquiry and usability improvement.
- Severity: Low.
- Observation: The participant asked whether password security
  and validation were implemented.
- Impact: Users could not see the minimum password length
  before submitting the registration form.
- Improvement: Display the existing minimum password
  requirement directly on the registration form.
- Owner: Naomi Kassaye Tuffa.
- Implementation: PR #44, revision `29fbf5a`.
- Status: Implemented and retested.
- Retest result: Passed with P01 and subsequently observed
  successfully by P02.

No authentication failure or password security vulnerability
was demonstrated during testing.

### UT-02 — Limited item categories

- Source: P01.
- Classification: Functional coverage limitation.
- Severity: Medium.
- Observation: The participant asked about additional
  item categories.
- Impact: Belongings outside Keys, IDs, Calculators and
  Chargers could not be classified appropriately.
- Improvement: Add a general Other category while preserving
  the existing categories and AI category mappings.
- Owner: Naomi Kassaye Tuffa.
- Implementation: PR #44, revision `29fbf5a`.
- Status: Implemented and retested.
- Retest result: Passed with P01 and P02.

### UT-03 — Application freeze after image selection

- Source: P02.
- Classification: Observed functional and usability defect.
- Severity: High.
- Tested revision: `b2bac8e`.
- Observation: After selecting an image from the gallery,
  the application became unresponsive for approximately
  four minutes.
- Impact: The participant could not continue the reporting
  workflow without moderator intervention.
- Recovery: The application was force-stopped and relaunched.
  The saved draft and selected image were restored, and
  the report was subsequently submitted successfully.
- Proposed improvement: Investigate the image-selection
  workflow and ensure the application recovers gracefully
  from stalled image-processing operations.
- Owner: To be confirmed.
- Status: Open; root cause not established.
- Retest result: Draft recovery and subsequent submission
  successful. A permanent fix has not been verified.

The successful recovery demonstrates the usefulness of
offline draft persistence. Restarting the application is
a workaround, not a confirmed resolution of the defect.

### UT-04 — Theme selector discoverability

- Source: P02.
- Classification: Observed navigation and discoverability issue.
- Severity: Low.
- Tested revision: `b2bac8e`.
- Observation: The participant initially searched for the
  theme selector on the Feed rather than in Profile.
- Impact: Additional time was required to locate the
  appearance settings.
- Participant suggestion: Make the theme selector accessible
  from the Feed.
- Proposed improvement: Evaluate a more discoverable route
  to appearance settings while preserving consistent navigation.
- Owner: To be confirmed with the Profile feature owner.
- Status: Proposed; not implemented as part of PR #44.
- Retest result: Pending implementation.

The participant eventually located the theme selector
independently. This was a discoverability issue rather
than an inability to complete the task.

### Additional observation — Reporting workflow

P01 considered reporting an item comparatively more difficult
than the other assigned tasks but completed it independently
and did not identify a specific confusing control.

P02 considered creating a report the easiest task, excluding
the application freeze.

These observations reflect individual participant experiences
and do not establish that the reporting interface is
consistently easy or difficult for all users.

## 6. Implemented changes and retesting

### 6.1 Implementation and revision traceability

The two improvements arising from the initial usability
session were implemented in PR #44.

- Initial usability test revision: `c939066`.
- Improvement implementation and P01 retest revision: `29fbf5a`.
- Subsequent peer-review correction revision: `09f398b`.
- P02 test revision and verified PR head: `b2bac8e`.
- PR #44 merge commit:
  `8b3674ca6fe1d7b40335ff7853ceb0ce7d7a19e1`.

PR #44 has been merged into `main`.

Following the initial implementation, peer-review corrections
added draft restoration regression coverage, updated
documentation and allowed password error messages to occupy
up to three lines.

The existing password validation and category behaviour
were otherwise preserved.

### 6.2 UT-01 — Registration password guidance

Before the improvement, the registration form enforced a
minimum password length of eight characters but did not
display the requirement before submission.

The registration form was updated to display:

`At least 8 characters.`

The existing authentication and password validation
requirements were unchanged.

P01 confirmed that the password guidance was visible and
found the improvement useful during retesting on
28 December 2026.

P02 successfully completed registration and noticed the
password guidance during the second session.

Result: Passed.

### 6.3 UT-02 — Other item category

Before the improvement, users could choose only Keys, IDs,
Calculators and Chargers.

The Other category was added to the application category
enum and Firestore validation allowlist.

Existing category names and AI category mappings were
preserved. Other remains a manual category choice rather
than an automatically suggested category.

During retesting, P01:

- Selected Other when creating a found umbrella report.
- Successfully submitted the report.
- Located the report using the Other category filter.

During the second session, P02 also successfully located
the newly submitted report using the Other category filter,
after recovering from the image-selection interruption.

The Feed filtering behaviour was verified manually during
participant testing.

Result: Passed.

### 6.4 Automated regression evidence

The following checks were recorded during implementation
and peer-review verification of PR #44.

| Verification | Result |
|---|---|
| Initial focused feature test run | 190 passed |
| Existing accessibility suite | 42 passed |
| Final PR branch Flutter test suite | 448 passed |
| Final PR branch line coverage | 75.29% |
| Final PR branch static analysis | No issues |
| Firestore security rules tests | 65 passed |
| Other category acceptance | Passed |
| Invalid category rejection | Passed |
| Registration password guidance | Passed |
| Other category draft persistence | Passed |
| Other category draft restoration | Passed |
| Flutter CI job | Passed |
| Firestore CI job | Passed |

The focused, accessibility and full-suite test counts
represent separate verification runs and are not added
together to calculate a total.

The automated results relate to PR #44 and do not
establish complete verification of every feature in the
final integrated application.

## 7. Screenshot evidence

The following screenshots document the implemented
improvements.

### Registration password guidance

Evidence for UT-01.

![Registration password guidance](docs/screenshots/password-guidance.png)

### Other category in item reporting

Evidence that Other is available as a manual category
selection in the Report Item form.

![Other category selection](docs/screenshots/other-category.png)

### Other category filtering

Evidence that a submitted Other-category report can be
located using the Feed category filter.

![Other category report in Feed](docs/screenshots/other-report.png)

These screenshots demonstrate application behaviour.
They are supporting evidence and are not substitutes for
the recorded usability observations.

## 8. Findings summary

| ID | Finding | Severity | Implementation status | Retest status |
|---|---|---|---|---|
| UT-01 | Password requirement transparency | Low | Implemented in PR #44 | Passed |
| UT-02 | Limited item categories | Medium | Implemented in PR #44 | Passed |
| UT-03 | Application freeze after gallery image selection | High | Open | Draft recovery passed; permanent fix not verified |
| UT-04 | Theme selector discoverability | Low | Proposed | Pending |

The findings distinguish participant enquiries and
functional coverage limitations from directly observed
application and navigation problems.

## 9. Remaining limitations

- Only two volunteers participated in the evaluation.
- Participants were recruited through convenience sampling.
- Testing was conducted on an Android emulator rather than
  physical devices.
- Individual task completion times were not recorded.
- The complete custodian workflow was not verified by
  either participant.
- A successful new claim submission was not confirmed
  during the second session.
- The cause of the image-selection freeze remains unresolved.
- The proposed theme discoverability improvement has not
  been implemented or retested.
- The final integrated production release was not evaluated
  during these sessions.

Further testing with students and custodians using physical
devices would provide stronger usability evidence.

## 10. Authorship and accountability

The usability sessions, implementation of PR #44, participant
retesting and preparation of this report were carried out
by Naomi Kassaye Tuffa.

F-S3 was originally allocated to Solyana Alemseged Zewdie.
The execution and documentation presented in this report
were completed by Naomi.

The corresponding contribution records and AI assistance
disclosures are maintained in `MILESTONE.md` and
`AI_USAGE.md`.

## 11. Conclusion

Two moderated usability sessions were conducted with
anonymized volunteers.

The initial participant independently completed all four
assigned tasks and raised questions concerning password
requirements and available item categories.

Both improvements were implemented in PR #44 and
successfully retested.

The second participant provided additional evidence of
successful registration, item discovery, reporting, category
filtering and claim-status checking.

The second session also identified two genuine problems:
an application freeze following gallery image selection
and difficulty locating the theme selector.

Although the image-selection interruption prevented normal
task completion, the application successfully restored the
saved draft and selected image after a restart. The
participant subsequently completed report submission.

Both participants expressed willingness to use CampusLost.

The evaluation provides positive evidence for the tested
workflows and identifies specific areas for improvement.
It does not establish that all usability problems have been
resolved or that the final production application has been
fully validated.
