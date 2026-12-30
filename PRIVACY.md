# CampusLost - Privacy and Data Handling

**Project:** CampusLost
**Milestone:** Final submission (in progress)
**Version:** Environment configuration revision
**Last updated:** 30 December 2026

## 1. Purpose

CampusLost helps university students report lost and
found items, search for reports, submit claims, and
recover belongings through authorized custodians.

The application processes information necessary for
these functions.

This document describes the final-milestone application
and its data handling arrangements. Backend and device
workflows have been verified against local emulators at
revision `654d68b`; production deployment and end-to-end
production service verification remain outstanding.

## 2. Data inventory

| Data collected or processed | Purpose | Storage and sharing | Optional? | Encrypted in transit? | User deletion available? |
|---|---|---|---|---|---|
| Full name | Identify users and claimants | Firestore user profile; claimant name in claim documents | No | Yes, in production | Not yet |
| Email address | Registration, authentication and email verification | Firebase Authentication and Firestore user profile | No | Yes, in production | Not yet |
| Password | Authentication | Processed by Firebase Authentication; not stored in Firestore | No | Yes, in production | Not through the app |
| User UID and role | Ownership and authorization | Firebase Authentication UID and Firestore profile | No | Yes, in production | Not yet |
| Item title, description, category and status | Lost and found reporting | Firestore and local Drift item cache | No for reporting | Yes, in production | Not yet |
| Item location and handover point | Locate and recover items | Firestore and local item cache; only predefined public campus IDs are sent to Nominatim for requested lookups | Location required; handover point depends on report type | Yes, in production | Not yet |
| Claimant identity, claim message and status | Evaluate ownership claims | Firestore; accessible to the claimant and authorized custodians | No for submitting a claim | Yes, in production | Not yet |
| Selected item photo | Preview and publish an item image | Local until submission; uploaded to Firebase Storage and readable by authorized verified university accounts under the implemented rules | Required for found reports, optional for lost reports | HTTPS in production; development emulator uses local HTTP | Remove before submission; remote deletion process pending |
| On-device AI category suggestion, per-photo consent and transient label/confidence | Optional category recommendation from the selected photo | Processed on the device using the bundled ML Kit model; consent and suggestion are held in memory only, labels are not saved, and no photo is sent to an AI server | Yes; the user initiates analysis and confirms or rejects the suggestion | Not transmitted by the AI feature | Withdraw consent or dismiss the suggestion; consent resets for a new photo |
| Theme preference | Preserve appearance settings | Local SharedPreferences storage (`theme_mode`) | Yes | Not transmitted to the backend | Can select system theme; no dedicated deletion action |
| Link from a found report to a lost report (`matchedItemId`) | Tell the owner of a lost item about a possible match | Firestore, local item cache and unsent draft; readable by signed-in users as part of the item report | Yes | Yes, in production | Draft link can be removed before submission; a submitted link cannot |
| Cached item reports | Provide offline access | Local Drift/SQLite database | Part of the caching feature | Not applicable to local storage | Sign-out or Clear Cached Data action |
| Unsent report draft and draft photo | Restore an unfinished report | Local Drift/SQLite database and app file storage; kept separately for each account | Created automatically while filling in the report form | Not transmitted until submission | Discard Draft action, or removed after successful submission |

Creation timestamps are also retained with profiles,
reports and claims to support ordering and record
management.

Firebase services may process technical service data
under their own privacy and service terms.

## 3. Access control

The Firestore security rules enforce the following
client access policy:

- Users may read their own profile.
- New profiles must belong to the authenticated user.
- Client registration can create only student accounts.
- Clients cannot update or delete user profiles.
- Authenticated users may read item reports.
- Users may create reports only under their own UID.
- Only custodians may perform permitted item status
  transitions.
- Item status transitions are restricted to the supported
  found-item claim and return workflow.
- Claims are readable by the claimant or a custodian.
- Only custodians may approve or reject claims.
- Claimant and reporter identities cannot be changed
  through status updates.
- Clients cannot delete item reports or claim documents.
- Unauthorized collections and operations are denied.

Custodian roles are provisioned through authorized
administrative access, not client registration.

At integrated revision `654d68b` on 30 December 2026,
111 Firestore and 6 Storage security rules tests passed
against their respective local emulators. These results
do not establish deployment or enforcement in production.

Integrated backend workflows were also verified on the
Android emulator. Production deployment remains pending.

Rules implementation: `firestore.rules` and `storage.rules`

Test implementation:
`tool/firestore_rules_tests/firestore.rules.test.mjs`

### Email verification

Firebase Authentication sends a verification email to the university
address at registration and when the user taps Resend. Firestore and
Storage access requires a verified `@aau.edu.et` address. The app keeps no
copy of verification links. A signed-in account outside the domain is
signed out at sign-in or session restore and the app's item cache is cleared.
This does not erase data that the Firebase SDK keeps on the device. Before verification, the account and the
entered display name are stored in Firebase Authentication, and no
Firestore profile is created.

## 4. Third-party services

### Firebase Authentication and Cloud Firestore

Firebase provides authentication and remote database
services in the integrated Android application.

Production Firebase connections use encrypted transport.
Cloud Firestore provides server-side encryption at rest.

The Android development flavour uses the isolated `demo-campuslost` Firebase project and local emulators. Its REST endpoint is the local test server in `tool/campus_rest_server`, which listens on loopback only and holds no user data.

Cleartext HTTP is permitted only in the Android development flavour to support local testing. Development should use synthetic accounts and test data.

The development network configuration is defined in:

- `android/app/src/development/AndroidManifest.xml`
- `android/app/src/development/res/xml/network_security_config.xml`

The production flavour connects to `campuslost-aau` and the public Nominatim HTTPS endpoint. Its manifest explicitly disables cleartext HTTP.

Production network configuration:

- `android/app/src/production/AndroidManifest.xml`

No production passwords, service-account keys or other
private credentials should be committed to the repository.

### On-device image labelling (Google ML Kit)

The optional category suggestion uses Google ML Kit image
labelling and the bundled TensorFlow Lite model
`assets/ml/item_classifier.tflite`. Inference is performed
on the selected photo locally. No name, email, claim,
location or photo is sent to an AI server for this feature.

Consent is requested for each photo and is held in memory
only. The transient label and confidence are not saved.
Users may decline or withdraw consent, dismiss a suggestion
or choose a category manually. Only explicit Use confirmation
changes the report category; that category is stored as
ordinary report data when the user submits.

AI consent and inference are separate from Firebase Storage
photo upload: accepting AI does not upload the photo and
declining AI does not prevent submission. See
[AI_FEATURE.md](AI_FEATURE.md) for limitations.

### OpenStreetMap Nominatim

CampusLost provides approximate campus locations for item
reports through the OpenStreetMap Nominatim REST service.

Report locations are matched locally against three supported
public AAU campuses: 4 Kilo, 5 Kilo and 6 Kilo.

A lookup is performed only when the user requests the campus
map. The service receives a predefined public OpenStreetMap
object ID and the required request parameters.

User-entered location text, report descriptions, handover
details, names, emails, credentials and claim messages
are not sent to Nominatim.

Unsupported locations do not trigger an external lookup.

Requests carry an application User-Agent containing the project
repository address, not a user identifier. In production the app reads the service address from
`config/placeService` on the Firestore server before each
lookup, so that an administrator can move or stop lookups. If it
cannot confirm a valid address, no lookup request is sent.

Opening the external OpenStreetMap link transfers the public
campus coordinates to the map service. External services may
also receive ordinary network request metadata.

## 5. Local storage and offline behaviour

The integrated Drift/SQLite cache retains at most the 50
newest item reports, ordered by creation date.

The cache limit is defined by maxCachedItems in:

lib/features/feed/domain/item_local_data_source.dart

The cached repository attempts remote reads first and
returns available cached reports following a network
failure. If no cached reports are available, the Feed
displays an error and retry action.

Cached reports may include report descriptions, locations,
handover details, reporter identifiers and item statuses.

The SharedPreferences settings repository persists the
selected theme locally using the theme_mode key.

The saved preference is restored when the application
starts, with the system theme used as the default.

The item cache is not a separate upload of device data,
and theme preferences remain local to the device.

The local database does not have a verified application-level
encryption mechanism. Cached information should therefore
be treated as accessible to someone with sufficient device
access.

The cache is cleared automatically on sign-out, and manually
through the Clear Cached Data action. Both remove the Drift item
cache and SharedPreferences entries beginning with campus_cache_,
and preserve the theme preference and remote records.

Item requests already running when clearing starts cannot save
their results to the cache afterwards. If cache clearing fails
during sign-out, the user is still signed out, a warning is
shown, and some cached data may remain on the device.

Offline browsing, theme restoration and cache clearing
were exercised during integrated Android emulator testing.

Unfinished report drafts are saved on the device, separately for
each signed-in account, so they can be restored after the app is
reopened. A draft is removed when it is discarded or after the
report is submitted successfully. Drafts are not removed by
sign-out or by the Clear Cached Data action, and are not
encrypted by the application.

Draft text is stored in the report_drafts table of the local
database. Draft photos are copied to the report_draft_images
folder in the app's private storage.

On web, drafts are kept in memory only and are lost when the page
is reloaded.

When a report is submitted, the app also saves the report ID,
creation time, uploaded photo reference and a copy of the entered
form details in SharedPreferences. This lets a retry after a
restart reuse the same ID instead of creating a duplicate. It is
removed after successful submission or Discard Draft, and remains
after sign-out and Clear Cached Data.

Offline submission of reports, offline claim submission and
synchronization are not implemented.

## 6. Data retention and deletion

The application does not currently provide a complete
account deletion feature or automatic remote data
retention schedule.

The current Firestore security rules prohibit clients
from deleting user profiles, item reports and claim
documents. These restrictions also apply to custodians
accessing Firestore through the client application.

Signing out clears the local item cache and designated
SharedPreferences cache entries, but does not delete remote
records.

The Clear Cached Data action removes locally cached item
reports and designated SharedPreferences cache entries.
It does not delete remote Firestore records or the saved
theme preference.

Integrated emulator testing confirmed cache clearing,
theme preservation and recovery of remote item records
after reconnection.

This action is not a complete device-data erasure mechanism.
Firebase SDK-managed data and other device-local files are
not covered by this guarantee.

A formal retention policy and authorized account and
remote data deletion mechanism remain future improvements.

## 7. Data minimization

The application should avoid collecting unnecessary
personal information.

Users should not include passwords, student identity
numbers, financial information, private addresses,
or unrelated personal details in public item descriptions
or claim messages.

Photo bytes are uploaded to Firebase Storage when the user submits a report.
Firestore stores only the relative object reference in imageUrl.
Verified university accounts can read shared item photos; only the uploading
account can create or delete its own objects under the implemented Storage
rules, subject to the applicable restrictions. The rules have passed local
emulator tests; production access and deployment are not yet verified.
The app does not generate public download links. Selected photos may contain
original image metadata; metadata stripping has not been verified. Do not
submit private proofs, personal identification details, or images of people.
Unsubmitted photos remain local. Automated retention, abandoned upload
cleanup, and account deletion are pending; production rules and bucket access
must be verified before release.
No analytics or advertising integration has been
identified in the current project setup.

## 8. Relevant source files

- firestore.rules
- storage.rules
- firebase.json
- lib/main.dart
- android/app/src/development/AndroidManifest.xml
- android/app/src/development/res/xml/network_security_config.xml
- android/app/src/production/AndroidManifest.xml
- lib/core/config/app_environment.dart
- lib/features/auth/domain/auth_user.dart
- lib/features/auth/presentation/providers/auth_providers.dart
- lib/features/feed/domain/item_report.dart
- lib/features/feed/domain/item_local_data_source.dart
- lib/features/feed/data/cached_item_repository.dart
- lib/features/feed/presentation/providers/items_provider.dart
- lib/features/claim/domain/claim_request.dart
- lib/features/claim/data/firestore_claim_repository.dart
- lib/features/claim/presentation/providers/claims_provider.dart
- lib/features/profile/data/combined_cache_maintenance.dart
- lib/features/profile/presentation/providers/profile_providers.dart
- lib/features/image_labelling/
- assets/ml/item_classifier.tflite
- lib/features/report_item/data/firebase_report_photo_repository.dart
- lib/features/report_item/data/local/report_draft_local_data_source.dart
- lib/features/report_item/data/local/pending_submission_store.dart
- lib/features/item_details/data/services/nominatim_service.dart
- lib/features/report_item/presentation/report_item_screen.dart
- tool/firestore_rules_tests/firestore.rules.test.mjs

## 9. Remaining privacy work

- Deploy and verify the approved production Firestore rules.
- Reverify authorization and data handling in the production
  environment before distribution.
- Review local cache protection and application-level encryption.
- Review Firebase SDK-managed storage and sign-out behaviour.
- Establish an appropriate retention and deletion policy.
- Address concurrent claim creation and approval consistency
  beyond the implemented atomic approval batch.
- Review aggregate Nominatim request limits before wider use.
- Reverify privacy disclosures on the final release build.

## 10. References

- Firebase Privacy and Security:
  https://firebase.google.com/support/privacy/
- Firebase Security Rules:
  https://firebase.google.com/docs/firestore/security/get-started
- OpenStreetMap Nominatim Usage Policy:
  https://operations.osmfoundation.org/policies/nominatim/
