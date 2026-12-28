# CampusLost Architecture and Design Decisions

## Overview

This document records architectural and implementation decisions made
during CampusLost development. It explains the selected approaches,
their alternatives, trade-offs, limitations and supporting evidence.

The implemented approaches are based on repository code, pull requests
and completed verification. Alternative approaches are documented as
technical comparisons and should not be interpreted as a record of
unverified historical team discussions.

## D-01: Cache-backed repository for offline browsing

**Owner:** Meron

### Context

Students may experience unstable internet connections while browsing
lost and found reports. Relying entirely on remote requests would make
previously loaded information unavailable when connectivity is lost.

### Alternatives

- Fetch all item reports directly from Firestore.
- Use an in-memory cache that is lost when the application closes.
- Maintain a persistent local cache behind the item repository.

### Decision

CampusLost uses a cache-backed item repository with Firestore as the
remote data source and Drift/SQLite as the persistent local data source.

Successful remote reads update the cache. When a network failure
occurs, previously cached items can be returned when available.
Successful remote mutations also update the local cache.

Cache writes are serialized, and generation tracking prevents requests
started before cache clearing from repopulating cleared data.

### Rationale and trade-offs

The repository abstraction keeps persistence details separate from the
presentation layer. Persistent storage improves offline browsing and
allows previously retrieved data to remain available after restarting
the application.

The approach introduces additional synchronization logic and requires
careful handling of stale data, storage failures and account changes.

### Consequences and limitations

- Cached data may not reflect the latest remote changes.
- Cache writes are best-effort and do not invalidate successful
  remote operations.
- Sign-out attempts to clear cached items.
- If sign-out cache clearing fails, a warning is presented and some
  cached information may remain on the device.
- Offline browsing does not imply unrestricted offline submission.

### Evidence

- PR #32: Local cache and persistence reliability.
- `lib/features/feed/data/cached_item_repository.dart`
- `lib/features/profile/data/combined_cache_maintenance.dart`
- `test/features/feed/cache_sign_out_race_test.dart`
- `test/features/profile/logout_cleanup_test.dart`


## D-02: Persistent offline drafts and retry-safe submissions

**Owner:** Meron

### Context

Preparing a lost or found report may involve entering descriptions,
selecting a category, providing a location and taking or selecting
a photograph. Interrupted connectivity or application restarts should
not require the user to recreate the entire report.

### Alternatives

- Keep unfinished reports only in application memory.
- Automatically queue every report for background submission.
- Save unfinished reports locally and allow explicit submission.

### Decision

CampusLost stores report drafts in a user-specific local Drift table.
Selected draft photos are copied to application file storage.

The application supports automatic draft saving, explicit Save Draft
and Discard Draft operations, and restoration after restarting the
application.

Pending submission information includes a stable report ID so retrying
an interrupted submission can reuse the same identifier.

### Rationale and trade-offs

Local draft persistence protects user effort without introducing a
complex background synchronization system.

Explicit submission allows the user to review the report and decide
when it should be sent to Firebase.

Stable identifiers reduce the risk of duplicate reports when a
submission is retried.

### Consequences and limitations

- Draft storage requires account separation and local cleanup.
- Photos consume additional local storage.
- Draft writing and discarding operations require coordination to
  prevent outdated writes from recreating discarded drafts.
- A locally saved draft is not yet a published report.
- Web drafts are kept in memory and do not survive page reload.
- Local cleanup failures must be reported honestly to the user.

### Evidence

- PR #37: Offline report drafts.
- `lib/features/report_item/data/local/report_drafts.dart`
- `lib/features/report_item/data/local/pending_submission_store.dart`
- `lib/features/report_item/presentation/providers/report_item_provider.dart`
- `test/features/report_item/draft_race_test.dart`
- `test/features/report_item/report_draft_recovery_test.dart`
- `test/features/report_item/pending_submission_test.dart`


## D-03: Campus-only REST lookup with environment isolation

**Owner:** Maryamawit

### Context

CampusLost uses a REST service to provide campus-location information.
The application also allows users to enter item locations as free text.

Sending arbitrary user-entered locations to an external service could
unnecessarily disclose private or identifying information.

### Alternatives

- Submit all user-entered locations to an external geocoding service.
- Store fixed campus coordinates without an external service.
- Identify supported campuses locally and perform restricted REST
  lookups when needed.

### Decision

CampusLost recognizes supported campus names and aliases locally.
The supported locations are 4 Kilo, 5 Kilo and 6 Kilo.

Only recognized campus identifiers are used for REST lookup. Unsupported
or potentially private free-text locations do not trigger requests.

The development environment uses a local REST test server with
controlled success and failure modes.

Production REST configuration is handled separately through the
restricted `config/placeService` configuration. Production endpoint
validation is applied before making requests.

### Rationale and trade-offs

Restricted lookup minimizes the location information transmitted to
external services while retaining useful campus-location functionality.

A separate development REST server allows repeatable testing of
successful responses, timeouts, rate limits, empty results and
malformed responses without relying on a live public service.

### Consequences and limitations

- Arbitrary room numbers and free-text locations are not geocoded.
- Campus map availability depends on valid service configuration.
- Production endpoint changes require authorized configuration.
- REST failures remain isolated within the campus map section.
- Production service-wide rate limiting and deployment requirements
  must be considered separately from per-device request spacing.
- The campus-only restriction is a team privacy design decision.

### Evidence

- PR #40: Final REST environments.
- `lib/features/item_details/data/services/nominatim_service.dart`
- `lib/features/item_details/presentation/place_lookup_provider.dart`
- `tool/campus_rest_server/`
- `test/features/item_details/data/nominatim_service_test.dart`
- `test/features/item_details/data/rest_server_smoke_test.dart`
- Production configuration rules in `firestore.rules`.


## D-04: Optional on-device AI category assistance

**Owner:** Maryamawit

### Context

Users may select an incorrect item category when preparing a report.
Image-based category suggestions can reduce this difficulty, but
processing photographs introduces privacy and accuracy concerns.

### Alternatives

- Require all users to select categories manually.
- Send photographs to a remote AI service for classification.
- Run a bundled image-classification model on the device and offer
  optional category suggestions.

### Decision

CampusLost uses a bundled ML Kit image-labeling model to provide
category suggestions for selected item photographs.

AI analysis requires explicit consent for each photo. The photograph
is analyzed on the device rather than being sent to an AI server.

The suggested category is advisory. Users can accept, dismiss or
decline the suggestion and can choose categories manually.

Selecting or replacing a photograph resets the applicable consent
and suggestion state.

### Rationale and trade-offs

On-device analysis reduces dependence on internet connectivity and
avoids transmitting photographs to a separate AI service.

Explicit consent preserves user control, while advisory suggestions
avoid treating classification output as guaranteed to be correct.

A bundled model is limited by its training data, supported categories
and ability to recognize unfamiliar or poor-quality photographs.

### Consequences and limitations

- AI assistance is optional and does not block report submission.
- Classification accuracy is not guaranteed.
- Recognized labels and consent choices are not retained as permanent
  report records in the implemented F-M2 workflow.
- Uploading a report photograph to Firebase Storage is a separate
  operation from AI analysis.
- The final privacy documentation must reflect the behaviour of
  the released application.

### Evidence

- PR #30: On-device image-labeling implementation.
- PR #34: AI consent and category suggestions.
- `AI_FEATURE.md`
- `assets/ml/item_classifier.tflite`
- `lib/features/image_labelling/`
- `test/features/image_labelling/ai_consent_provider_test.dart`
- `test/features/image_labelling/category_suggestion_section_test.dart`


## D-05: Separate development and production environments

**Owner:** Naomi

### Context

Development and testing require synthetic user accounts, repeatable
backend behaviour and controlled failures. Using the production
backend for routine testing could affect real application data and
increase the risk of configuration mistakes.

### Alternatives

- Use one Firebase project and application configuration for all
  development and production activities.
- Maintain separate configurations through manual source changes.
- Define distinct application flavours with environment-specific
  service configuration.

### Decision

CampusLost defines two Android product flavours:

| Environment | Application ID | Display name |
|---|---|---|
| Development | `et.edu.aau.campuslost.dev` | CampusLost Dev |
| Production | `et.edu.aau.campuslost` | CampusLost |

The development flavour connects to the local Firebase Emulator
Suite and local REST test service.

The production flavour is configured for the real Firebase project
and the authorized production REST environment.

Environment configuration is centralized rather than requiring
manual edits to feature repositories whenever the application is built.

### Rationale and trade-offs

Distinct application identifiers allow development and production
builds to be installed separately.

Isolating development data supports repeatable testing and prevents
routine development activities from modifying production records.

The approach requires additional configuration and verification
because both environments must be tested independently.

### Consequences and limitations

- Development testing uses synthetic accounts and data.
- Production credentials and signing material must not be committed
  to the repository.
- Production security rules, service configuration and signed release
  installation require separate verification.
- A successful development build does not establish production
  readiness.
- Final deployment and release evidence is recorded in `RELEASE.md`.

### Evidence

- PR #29: Development and production flavour configuration.
- PR #33: Camera, permissions and Firebase Storage integration.
- PR #40: Environment-specific REST configuration.
- `android/app/build.gradle.kts`
- `lib/core/config/app_environment.dart`
- `test/core/config/app_environment_test.dart`
- `README.md`
- `RELEASE.md`


## Maintenance and review

These decisions describe the implemented architecture at the time
of the final milestone preparation.

Decision owners should confirm the documented rationale and
trade-offs. Any subsequent architectural changes must be reflected
in the appropriate decision, privacy and release documentation.

Implementation evidence must be distinguished from final production
verification. Pending deployment, accessibility, user-testing or
release work should not be treated as completed until actual
verification has been recorded.