# CampusLost Final Presentation Plan

## Official presentation requirements

- Date: 4 and 5 January 2027
- Presentation duration: 12 minutes
- Questions: 5 minutes
- Weight: 15% of the project mark
- Maximum slides: 8
- Maximum code excerpt length: 10 lines
- Every team member must speak.
- Every team member must prepare to answer questions about any
  part of the application.
- USER_TEST.md must be submitted before the presentation.

## Presentation schedule

| Slide | Topic | Presenter | Time |
|---|---|---|---|
| 1 | Problem and users | Naomi | 0:00-0:50 |
| 2 | Live demo: search, reporting, photo and AI | Naomi and Maryamawit | 0:50-3:20 |
| 3 | Live demo: offline drafts and matching | Meron | 3:20-5:10 |
| 4 | Live demo: claims and custodian workflow | Maryamawit | 5:10-6:45 |
| 5 | Architecture and code decisions | Naomi and Meron | 6:45-8:30 |
| 6 | Testing and development process | Meron and Naomi | 8:30-9:40 |
| 7 | User feedback and accessibility | Solyana | 9:40-10:45 |
| 8 | Reflection and conclusion | All members | 10:45-12:00 |

## Slide 1: Problem and users

- Explain the difficulty of recovering lost campus belongings.
- Introduce students and authorized custodians as the target users.
- Explain why a centralized mobile application is useful.

## Slides 2-4: Live demonstration

Prepare signed-in synthetic accounts and sample data before the
presentation.

Demonstrate the following workflows using the final verified
application:

1. Search and filter the Feed.
2. Open item details and demonstrate campus lookup.
3. Create a lost or found report.
4. Demonstrate photo capture or selection.
5. Demonstrate optional AI category assistance and consent.
6. Demonstrate an invalid-input or network-error case.
7. Demonstrate saving and restoring an offline draft.
8. Demonstrate the possible-match workflow if merged and verified.
9. Submit a claim and check My Activity.
10. Demonstrate authorized custodian review and return processing.

Prepare existing synthetic reports and claims where necessary to
avoid spending time repeatedly entering data.

Use already authenticated sessions for the relevant account roles
where possible.

If a feature is unavailable in the submitted application, state
the limitation rather than demonstrating fabricated functionality.

## Slide 5: Architecture and data flow

Use one architecture diagram showing:

- Flutter feature screens.
- Riverpod state management.
- Domain models and repository interfaces.
- Firebase Authentication, Firestore and Storage.
- Drift/SQLite and SharedPreferences.
- Campus REST service.
- On-device ML Kit image labeling.

Explain one representative data flow:

    User action
        |
    Flutter screen
        |
    Riverpod provider
        |
    Repository interface
        |
    Data implementation
        |
    Remote service or local persistence

Identify one implementation the team is proud of and one
implementation the team would improve.

Suggested examples:

- Proud of: cache-backed repository and serialized cache writes.
- Would improve: global REST request coordination and remaining
  limitations in offline synchronization.

Confirm the examples against the final implementation.

Any displayed code excerpt must contain no more than ten lines.

## Slide 6: Testing and development process

- Unit and widget tests.
- Repository and failure-path tests.
- Security-rule tests.
- Accessibility and responsive layout tests.
- Integration and device tests, where verified.
- GitHub Actions CI.
- Feature branches, pull requests and formal peer reviews.

Insert final verification results from the submitted revision:

- Flutter tests: pending final verification.
- Line coverage: pending final verification.
- Firestore and Storage rules tests: pending final verification.
- CI status: pending final verification.
- Signed production release: pending final verification.

Do not use test counts from different branches as the final
submission results.

## Slide 7: User feedback and accessibility

- Summarize actual anonymized user-testing findings.
- Explain the changes made in response to those findings.
- Show before-and-after evidence where available.
- Explain accessibility testing at 360dp and 900dp.
- Present the corrected Review Claims layout as an accessibility
  improvement.
- Identify remaining manual accessibility limitations honestly.

USER_TEST.md is the source of the usability-testing evidence.

## Slide 8: Reflection and conclusion

Every team member contributes a brief reflection covering:

- What they learned.
- One improvement they would make.
- How they used AI assistance, if applicable.
- What they independently verified.

The final conclusion should connect the completed application
back to the original campus lost-and-found problem.

## Demonstration preparation

- Prefer a real phone mirrored using scrcpy.
- Keep the Android emulator as a backup.
- Install the intended build before the presentation.
- Prepare signed-in synthetic student and custodian accounts.
- Prepare suitable photographs, reports and claims.
- Test the selected backend environment.
- Prepare a short screen recording as a demonstration fallback.
- Rehearse using a twelve-minute timer.
- Use large text and no more than eight slides.

Clearly identify whether the demonstration uses the development
or production environment.

## Individual question preparation

Questions last five minutes after the presentation.

Each member receives an individual score for their answers.
All members must understand:

- The feature-first architecture.
- Widget-to-provider-to-repository data flow.
- Firebase security rules and authorization.
- Local caching and draft persistence.
- REST integration and failure handling.
- On-device AI and consent.
- Testing and CI.
- Flavour configuration and release signing.
- The major contributions of every teammate.

Each member should be ready to explain specific code rather
than relying only on memorized conceptual definitions.

## Marking criteria

| Criterion | Points |
|---|---:|
| Working demonstration of main stories | 5 |
| Architecture and data flow | 4 |
| Testing and process evidence | 2 |
| Reflection and AI verification | 2 |
| Individual answers to questions | 2 |
| Total | 15 |