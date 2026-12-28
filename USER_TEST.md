
# CampusLost — User Testing Report

## 1. Purpose

The purpose of this usability test was to evaluate whether a
first-time volunteer could independently complete the main
CampusLost workflows and identify potential improvements before
final submission.

## 2. Participant and testing environment

| Field | Details |
|---|---|
| Participant | P01 — anonymized volunteer |
| Date | 28 December 2026 |
| Application revision | `c939066` |
| Platform | Android 17 emulator, API 37 |
| Application flavour | Development |
| Testing method | Moderated usability test |
| Session duration | Approximately 7 minutes |
| Consent | Participant agreed to anonymous documentation of feedback |
| Test data | Synthetic accounts and item reports |

No production records or participant credentials are included
in this report.

## 3. Test tasks and results

| Task | Result | Assistance required |
|---|---|---|
| Find the scientific calculator report and inspect its details | Completed | None |
| Submit a claim for the black USB-C charger and check its status | Completed | None |
| Create a Found report for a set of keys | Completed | None |
| Change the application to dark mode and return to the Feed | Completed | None |

The participant independently completed all four tasks, giving
a task completion rate of 100% for this session.

The entire session lasted approximately seven minutes.
Individual task durations were not recorded.

## 4. Participant feedback

| Question | Response |
|---|---|
| Was the application easy to navigate? | Yes |
| Which task was the most difficult? | Reporting an item, comparatively |
| Was anything missing or unclear? | No |
| What would you improve? | All is good |
| Would you use CampusLost if you lost something on campus? | Yes |

The participant also asked about password security and validation,
and whether additional item categories were available.

## 5. Findings and proposed improvements

### UT-01 — Password requirement transparency

- Classification: User enquiry and usability improvement.
- Owner: Naomi Kassaye Tuffa.
- Implementation status: Completed in PR #44.
- Retest: Passed; participant found the improvement useful.

### UT-02 — Limited item categories

- Severity: Medium — functional coverage limitation.
- Improvement: Added an Other category while preserving existing category mappings.
- Implementation status: Completed in PR #44.
- Owner: Naomi Kassaye Tuffa.
- Retest: Passed; participant found the improvement useful.

### Additional observation — Reporting workflow

The participant considered reporting an item comparatively
more difficult than the other tasks.

However, the participant completed the task independently
and did not identify a specific confusing control, error
or usability defect.

This observation is retained as feedback rather than classified
as a confirmed application bug.


## 6. Changes and retesting

**Implementation:** PR #44

**Implementation revision:** `29fbf5a`

**CI verification:** Both Flutter and Firestore CI jobs passed.
The pull request was open and mergeable when verified.

Following the initial usability session, two targeted improvements
were implemented on the `fix/user-testing-improvements` branch.

Both improvements were retested by participant P01 on 28 December
2026 using the updated Android development build.

### UT-01 — Password requirement transparency

Before the improvement, the minimum password length was enforced
through validation but was not displayed before submission.

The registration form was updated to display:

`At least 8 characters.`

The existing password validation and authentication behaviour
were unchanged.

During the follow-up test, the participant confirmed that the
password requirement was visible on the registration form.

Result: Passed. The participant found the improvement useful.

### UT-02 — Limited item categories

Before the improvement, users could select only Keys, IDs,
Calculators and Chargers.

The Other category was added to the application category enum
and Firestore validation allowlist. Existing AI category mappings
were preserved.

During retesting, the participant:

- Selected Other when creating a found umbrella report.
- Successfully submitted the report.
- Located the report using the Other category filter.

Result: Passed. The participant found the additional category
useful.

### Automated regression evidence

| Verification | Result |
|---|---|
| Focused feature tests | 190 passed |
| Existing accessibility suite | 42 passed |
| Firestore security rules tests | 65 passed |
| Other category acceptance | Passed |
| Invalid category rejection | Passed |
| Registration password guidance | Passed |

Both improvements passed participant retesting. The original
password feedback remains classified as a user enquiry and
requirement-transparency improvement, not a confirmed security
vulnerability.


## 7. Remaining limitations

- The initial session included one volunteer.
- The participant was recruited through convenience sampling.
- Testing was conducted on an emulator rather than a physical phone.
- Individual task completion times were not recorded.
- The custodian workflow was not covered in this session.
- A second volunteer and follow-up testing would provide stronger
  usability evidence.
- Some application features were still awaiting final integration.

## 8. Final conclusion

The participant independently completed all four assigned tasks
during an approximately seven-minute usability session and
expressed willingness to use CampusLost.

The session identified a limitation in item category coverage
and an opportunity to make password requirements clearer.

Both findings were addressed through targeted improvements
implemented in PR #44. Participant P01 successfully retested
both improvements and found them useful.

Although the session provides positive usability evidence,
the results are limited to one volunteer and the selected
student workflows. Further testing with additional students
and custodians on physical devices would strengthen the
evaluation.