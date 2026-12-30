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

### 2.1 Tested application scope

The initial revision, `c939066`, included the existing
authentication, Feed, item reporting, claiming, Profile,
local caching and offline draft workflows.

The second session used revision `b2bac8e`, which included
the Other category, registration password guidance and
subsequent peer-review corrections from PR #44.

Neither session represents verification of the complete
final integrated production release.

### 2.2 Testing procedure

The moderator verbally introduced the tasks to each
participant without demonstrating the steps required to
complete them.

Participants interacted with the application themselves
and were allowed to explore the interface independently.

The moderator observed task completion, navigation
difficulties, participant questions and application
behaviour. Participant feedback was recorded after the
tasks.

During the first session, no moderator assistance was
required to complete the four assigned tasks.

During the second session, the moderator intervened
when P02 reported that the application had become
unresponsive following gallery image selection.

No other assistance was reported for the completed
student workflows. Where assistance or completion could
not be confirmed, the result is marked as not recorded
or not confirmed rather than assumed.

### 2.3 Completion criteria

The following criteria were used to describe the
observed task outcomes:

- Completed: The intended application outcome was
  achieved.
- Completed independently: The outcome was achieved
  without moderator assistance.
- Completed with intervention: The intended outcome
  was achieved after moderator assistance or technical
  recovery.
- Not completed: The intended outcome was not achieved
  during the session.
- Not confirmed: The available observations do not
  establish whether the intended outcome was achieved.

Successful recovery of an interrupted draft is recorded
separately from successful completion of the original
reporting task without interruption.

The task instructions below are reconstructed from
the moderator's recorded task descriptions. They are
not presented as verbatim transcripts of the verbal
instructions.

Individual task times and a complete transcript of
moderator-participant interactions were not recorded.

## 3. Session 1 — Initial usability evaluation

### 3.1 Participant task instructions

The participant was verbally asked to perform the
following activities:

1. Find the scientific calculator report and inspect
   the item details.
2. Submit a claim for the black USB-C charger and
   check the status of the claim.
3. Create a Found report for a set of keys.
4. Change the application to dark mode and return
   to the Feed.

No demonstration of the navigation or completion
steps was provided.

### 3.2 Tasks and results

| Task | Successful completion criterion | Result | Assistance required |
|---|---|---|---|
| Find the scientific calculator report | Locate the report and open its details | Completed | None |
| Submit and track a claim for the black USB-C charger | Submit the claim and view its status | Completed | None |
| Create a Found report for a set of keys | Successfully submit the report | Completed | None |
| Change to dark mode and return to the Feed | Apply dark mode and navigate back to the Feed | Completed | None |

P01 independently completed all four assigned tasks,
giving a task completion rate of 100% for this session.

The session lasted approximately seven minutes.
Individual task completion times were not recorded.

### 3.3 Participant feedback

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
functional coverage rather than demonstrated task failures.

## 4. Session 2 — Follow-up usability evaluation

The second session evaluated the updated registration
and reporting workflows and provided additional evidence
about draft recovery, item filtering and navigation.

### 4.1 Participant task instructions

The recorded task descriptions and activities for the
second session included:

1. Register an account and observe the password
   requirement guidance.
2. Find the scientific calculator report.
3. Create and submit a Found report using an image
   selected from the gallery.
4. Locate the submitted report using the Other
   category filter.
5. Use the claim workflow and check claim status.
6. Attempt the custodian review workflow.
7. Locate the application theme selector.

Recovering the interrupted report draft was a response
to the unexpected image-selection freeze, not an
independently planned usability task.

The available notes do not establish the exact verbal
wording or the complete boundaries of every assigned
task. Consequently, additional observations and claim
workflow outcomes are reported separately.

### 4.2 Tasks and results

| Task or observed activity | Successful completion criterion | Result | Assistance required |
|---|---|---|---|
| Register an account and observe password guidance | Complete registration and notice the requirement | Completed | No assistance reported |
| Find the scientific calculator report | Locate the intended report | Completed | No assistance reported |
| Create and submit a Found report with an image | Successfully submit the report | Completed after application recovery | Moderator intervention |
| Recover the interrupted report draft and selected image | Restore the saved fields and image | Successful | Moderator restarted the application |
| Locate the submitted report using the Other category filter | Display the submitted report through filtering | Completed | No assistance reported |
| Check claim status | View a claim and its recorded status | Completed | No assistance reported |
| Submit a new claim | Successfully create a new claim | Not confirmed | Not recorded |
| Complete the custodian review workflow | Complete the intended custodian actions | Not completed | Not recorded |
| Locate the theme selector | Find the appearance settings | Completed after searching | None |

Checking claim status and submitting a new claim are
distinct outcomes.

P02 successfully viewed claim status. However, the
available session notes do not establish that P02
submitted a new claim during that session.

The status-checking result is therefore recorded as
completed, while new claim submission remains
unconfirmed. The report does not assume that the
displayed claim was newly created by P02.

### 4.3 Image-selection interruption and recovery

During the Found-report task, P02 selected an image
from the gallery.

After the gallery closed, the application remained
unresponsive for approximately four minutes. An image
selection progress indicator was visible, and the
participant could not continue normally.

The participant informed the moderator that the
application was stuck.

The moderator then attempted to recover the application
using Flutter's development restart mechanisms.
The available terminal output records a hot reload.
The moderator also reported an unsuccessful restart
attempt, but the complete sequence of Flutter recovery
commands was not retained.

These Flutter recovery attempts did not resolve the
observed interruption.

The Android emulator remained responsive outside the
CampusLost application.

The moderator subsequently used Android Debug Bridge
commands to force-stop and relaunch the development
application.

The application package targeted was:

`et.edu.aau.campuslost.dev`

The Android force-stop and relaunch were separate from
the earlier Flutter recovery attempts.

After relaunching, the saved report draft and selected
image were restored successfully.

The participant resumed the reporting workflow,
submitted the report and located it using the Other
category filter.

The participant performed the original reporting
activity and resumed it after recovery. The technical
recovery commands were performed by the moderator.

The successful submission is therefore classified as
completion with moderator intervention rather than
uninterrupted independent task completion.

The root cause of the interruption was not established.
The successful recovery does not demonstrate that the
underlying image-selection problem has been permanently
resolved.

### 4.4 Theme selector observation

The participant initially searched for the theme
selector on the Feed screen rather than in Profile.

After spending additional time searching, the
participant independently located the theme selector
in Profile without moderator assistance.

The participant suggested making the theme selector
accessible from the Feed.

The complete session lasted approximately ten minutes,
including the image-selection interruption.

An overall percentage-based task completion rate is
not reported for P02 because the exact total number
of independently assigned tasks and all their outcomes
were not sufficiently established.

### 4.5 Participant feedback

| Question | Response |
|---|---|
| Which task was the easiest? | Creating an item report, apart from the application freeze |
| Which task was the most difficult? | Finding the theme selector |
| What would you improve? | Make the theme selector accessible from the Feed |
| Would you use CampusLost on campus? | Yes |

## 5. Findings and proposed improvements

### 5.1 Severity definitions

Severity describes the observed effect on the
participant's ability to use the application:

- High: A problem prevents normal task completion
  or requires technical recovery or moderator
  intervention.
- Medium: A functional or usability limitation
  significantly reduces the suitability of a workflow,
  although users may still complete the task.
- Low: A minor clarity, navigation or discoverability
  issue that does not prevent eventual completion.

These classifications describe usability impact
observed during the sessions. They are not security
vulnerability ratings.

### UT-01 — Password requirement transparency

- Source: P01.
- Classification: User enquiry and usability improvement.
- Severity: Low.
- Observation: The participant asked whether password
  security and validation were implemented.
- Impact: Users could not see the minimum password
  length before submitting the registration form.
- Improvement: Display the existing minimum password
  requirement directly on the registration form.
- Owner: Naomi Kassaye Tuffa.
- Implementation: PR #44, revision `29fbf5a`.
- Status: Implemented and retested.
- Retest result: Passed with P01 and subsequently
  observed successfully by P02.

No authentication failure or password security
vulnerability was demonstrated during testing.

### UT-02 — Limited item categories

- Source: P01.
- Classification: Functional coverage limitation.
- Severity: Medium.
- Observation: The participant asked about additional
  item categories.
- Impact: Belongings outside Keys, IDs, Calculators and
  Chargers could not be classified appropriately.
- Improvement: Add a general Other category while
  preserving the existing categories and AI category
  mappings.
- Owner: Naomi Kassaye Tuffa.
- Implementation: PR #44, revision `29fbf5a`.
- Status: Implemented and retested.
- Retest result: Passed with P01 and P02.

### UT-03 — Application freeze after image selection

- Source: P02.
- Classification: Observed functional and usability defect.
- Severity: High.
- Tested revision: `b2bac8e`.
- Observation: After selecting an image from the
  gallery, the application became unresponsive for
  approximately four minutes.
- Impact: The participant could not continue the
  reporting workflow without moderator intervention.
- Recovery: Flutter recovery attempts were unsuccessful.
  The moderator subsequently force-stopped and
  relaunched the Android development application.
  The saved draft and selected image were restored,
  and the participant submitted the report.
- Proposed improvement: Investigate the image-selection
  workflow and ensure the application recovers gracefully
  from stalled image-processing operations.
- Owner: Pending assignment in consultation with the
  relevant Report Item feature owner.
- Status: Open; root cause not established.
- Retest result: Draft recovery and subsequent submission
  successful. A permanent fix has not been verified.

The successful recovery demonstrates the usefulness of
offline draft persistence. Restarting the application
is a workaround, not a confirmed resolution of the
defect.

### UT-04 — Theme selector discoverability

- Source: P02.
- Classification: Observed navigation and discoverability
  issue.
- Severity: Low.
- Tested revision: `b2bac8e`.
- Observation: The participant initially searched for
  the theme selector on the Feed rather than in Profile.
- Impact: Additional time was required to locate the
  appearance settings.
- Participant suggestion: Make the theme selector
  accessible from the Feed.
- Proposed improvement: Evaluate a more discoverable
  route to appearance settings while preserving
  consistent navigation.
- Owner: Pending confirmation with the Profile feature
  owner.
- Status: Proposed; not implemented as part of PR #44.
- Retest result: Pending implementation.

The participant eventually located the theme selector
independently. This was a discoverability issue rather
than an inability to complete the task.

### Additional observation — Reporting workflow

P01 considered reporting an item comparatively more
difficult than the other assigned tasks but completed
it independently and did not identify a specific
confusing control.

P02 considered creating a report the easiest task,
excluding the application freeze.

These observations reflect individual participant
experiences and do not establish that the reporting
interface is consistently easy or difficult for all
users.

## 6. Implemented changes and retesting

### 6.1 Implementation and revision traceability

PR #44 contains the application improvements and their
automated regression tests.

PR #45 primarily documents the usability evaluation,
participant feedback, retesting, screenshots and
contribution evidence. It does not independently
introduce the application improvements attributed
to PR #44.

The relevant revisions are:

- Initial usability test revision: `c939066`.
- Improvement implementation and P01 retest revision:
  `29fbf5a`.
- Subsequent peer-review correction revision: `09f398b`.
- P02 test revision and verified PR #44 head: `b2bac8e`.
- PR #44 merge commit:
  `8b3674ca6fe1d7b40335ff7853ceb0ce7d7a19e1`.

PR #44 has been merged into `main`.

Following the initial implementation, peer-review
corrections added draft restoration regression coverage,
updated documentation and allowed password error messages
to occupy up to three lines.

The existing password validation and category behaviour
were otherwise preserved.

### 6.2 UT-01 — Registration password guidance

Before the improvement, the registration form enforced
a minimum password length of eight characters but did
not display the requirement before submission.

The registration form was updated to display:

`At least 8 characters.`

The existing authentication and password validation
requirements were unchanged.

P01 confirmed that the password guidance was visible
and found the improvement useful during retesting
on 28 December 2026.

P02 successfully completed registration and noticed
the password guidance during the second session.

Result: Passed.

### 6.3 UT-02 — Other item category

Before the improvement, users could choose only Keys,
IDs, Calculators and Chargers.

The Other category was added to the application
category enum and Firestore validation allowlist.

Existing category names and AI category mappings
were preserved. Other remains a manual category
choice rather than an automatically suggested category.

During retesting, P01:

- Selected Other when creating a found umbrella report.
- Successfully submitted the report.
- Located the report using the Other category filter.

During the second session, P02 also successfully
located the newly submitted report using the Other
category filter, after recovering from the
image-selection interruption.

The Feed filtering behaviour was verified manually
during participant testing.

Result: Passed.

### 6.4 Automated regression evidence — PR #44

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
represent separate verification runs and are not
added together to calculate a total.

These results relate to PR #44, whose verified head
was `b2bac8e`. PR #45 includes them as supporting
evidence for the implemented usability improvements.

They do not establish complete verification of
every feature in the final integrated application.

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

Evidence that a submitted Other-category report can
be located using the Feed category filter.

![Other category report in Feed](docs/screenshots/other-report.png)

These screenshots demonstrate application behaviour.

They are supporting evidence and are not substitutes
for the recorded usability observations.

## 8. Findings and participant comparison

### 8.1 Findings summary

| ID | Finding | Severity | Implementation status | Retest status |
|---|---|---|---|---|
| UT-01 | Password requirement transparency | Low | Implemented in PR #44 | Passed |
| UT-02 | Limited item categories | Medium | Implemented in PR #44 | Passed |
| UT-03 | Application freeze after gallery image selection | High | Open | Draft recovery passed; permanent fix not verified |
| UT-04 | Theme selector discoverability | Low | Proposed | Pending |

The findings distinguish participant enquiries and
functional coverage limitations from directly observed
application and navigation problems.

### 8.2 Participant feedback comparison

| Aspect | P01 | P02 |
|---|---|---|
| Reporting experience | Comparatively most difficult task, but completed independently | Easiest task apart from the application freeze |
| Navigation | Reported that the app was easy to navigate | Initially struggled to locate the theme selector |
| Theme selection | Completed independently | Located independently after searching |
| Password requirements | Asked about password validation and security | Noticed the implemented guidance |
| Item categories | Requested additional categories | Successfully used the Other filter |
| Suggested improvement | No general improvement suggested; asked about passwords and categories | Make theme selection accessible from the Feed |
| Would use CampusLost | Yes | Yes |

The participants differed in their perception of
the reporting workflow and ease of locating the theme
selector.

Both expressed willingness to use CampusLost.

### 8.3 Task completion summary

| Participant | Task outcomes | Assistance |
|---|---|---|
| P01 | All four assigned tasks completed | None |
| P01 retest | Password guidance and Other-category reporting and filtering verified | No additional assistance recorded |
| P02 | Registration, item discovery, Other-category filtering, claim-status checking and theme-selector discovery completed | No assistance reported for these outcomes |
| P02 | Found-report submission and interrupted draft recovery successful | Moderator technical intervention |
| P02 | New claim submission not confirmed | Not recorded |
| P02 | Custodian review not completed | Not recorded |

Only P01's initial session has a reported overall
completion percentage because its assigned tasks and
outcomes were sufficiently established.

## 9. Remaining limitations

- Only two volunteers participated in the evaluation.
- Participants were recruited through convenience
  sampling.
- Testing was conducted on an Android emulator rather
  than physical devices.
- Individual task completion times were not recorded.
- The exact verbal task instructions and full moderator
  interaction transcripts were not retained.
- The complete custodian workflow was not verified
  by either participant.
- A successful new claim submission was not confirmed
  during the second session.
- The cause of the image-selection freeze remains
  unresolved.
- The proposed theme discoverability improvement
  has not been implemented or retested.
- Ownership of the unresolved findings remains
  pending confirmation.
- The final integrated production release was not
  evaluated during these sessions.

Further testing with students and custodians using
physical devices would provide stronger usability
evidence.

## 10. Authorship and accountability

The usability sessions, implementation of PR #44,
participant retesting and preparation of this report
were carried out by Naomi Kassaye Tuffa.

F-S3 was originally allocated to Solyana Alemseged
Zewdie.

On 27 December 2026, during a team meeting on Telegram,
the team agreed to reassign F-S3 to Naomi Kassaye Tuffa.

The reassignment took place before the first usability
session on 28 December 2026.

PR #44 records the application improvements and
automated regression tests authored by Naomi.

PR #45 records the user-testing evidence, participant
feedback, retesting, screenshots and supporting
documentation prepared by Naomi.

The corresponding contribution records and AI
assistance disclosures are maintained in
`MILESTONE.md` and `AI_USAGE.md`.

### 10.1 Requirements-to-evidence summary

| F-S3 requirement | Supporting evidence | Status |
|---|---|---|
| Identify who tested the application | Section 2 | Documented using anonymized identifiers |
| Describe assigned tasks and testing procedure | Sections 2–4 | Documented; verbal instructions reconstructed from notes |
| Record at least three tasks | Sections 3 and 4 | Documented |
| Record genuine participant problems | UT-03 and UT-04 in Section 5 | Documented; unresolved |
| Document changes arising from participant feedback | UT-01 and UT-02 in Sections 5 and 6 | Implemented in PR #44 |
| Retest implemented usability improvements | Sections 6.2 and 6.3 | Passed with participant evidence |
| Provide supporting screenshots | Section 7 and `docs/screenshots/` | Included |
| Record testing limitations | Section 9 | Documented |
| Identify contribution ownership and AI assistance | Section 10, `MILESTONE.md` and `AI_USAGE.md` | Documented |

The two implemented improvements originated from
participant enquiries and functional coverage feedback.

The two directly observed problems identified during
P02's session remain unresolved. The report does not
claim that those problems were fixed.

## 11. Conclusion

Two moderated usability sessions were conducted with
anonymized volunteers.

The initial participant independently completed all
four assigned tasks and raised questions concerning
password requirements and available item categories.

Both improvements were implemented in PR #44 and
successfully retested.

The second participant provided additional evidence
of successful registration, item discovery,
reporting, category filtering and claim-status
checking.

The second session also identified two genuine
problems: an application freeze following gallery
image selection and difficulty locating the theme
selector.

Although the image-selection interruption prevented
normal task completion, the application successfully
restored the saved draft and selected image following
moderator-assisted Android application recovery.

The participant subsequently completed report
submission.

Both participants expressed willingness to use
CampusLost.

The evaluation provides positive evidence for the
tested workflows and identifies specific areas for
improvement. It does not establish that all usability
problems have been resolved or that the final
production application has been fully validated.
