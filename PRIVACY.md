# CampusLost — Privacy and Data Handling

**Project:** CampusLost
**Milestone:** 2
**Version:** First pass (revised)
**Last updated:** 21 December 2026

## 1. Purpose

CampusLost helps university students report lost and
found items, search for reports, submit claims, and
recover belongings through authorized custodians.

The application processes information necessary for
these functions.

This document describes the intended Milestone 2 data
handling arrangements. Backend integration and final
device verification are still in progress.

## 2. Data inventory

| Data collected or processed | Purpose | Storage and sharing | Optional? | Encrypted in transit? | User deletion available? |
|---|---|---|---|---|---|
| Full name | Identify users and claimants | Firestore user profile; claimant name in claim documents | No | Yes, in production | Not yet |
| Email address | Registration and authentication | Firebase Authentication and Firestore user profile | No | Yes, in production | Not yet |
| Password | Authentication | Processed by Firebase Authentication; not stored in Firestore | No | Yes, in production | Not through the app |
| User UID and role | Ownership and authorization | Firebase Authentication UID and Firestore profile | No | Yes, in production | Not yet |
| Item title, description, category and status | Lost and found reporting | Firestore; local item cache integration pending | No for reporting | Yes, in production | Not yet |
| Item location and handover point | Locate and recover items | Firestore; only predefined public campus IDs are sent to Nominatim for requested lookups | Location required; handover point depends on report type | Yes, in production | Not yet |
| Claimant identity, claim message and status | Evaluate ownership claims | Firestore; accessible to the claimant and authorized custodians | No for submitting a claim | Yes, in production | Not yet |
| Selected item photo | Preview an item image | Device-local handling; cloud image uploads are not implemented | Yes | No transmission currently implemented | Device-local controls |
| Theme preference | Preserve appearance settings | Local SharedPreferences storage (`theme_mode`) | Yes | Not transmitted to the backend | Can select system theme; no dedicated deletion action |
| Cached item reports | Provide offline access | Local Drift database; application integration pending | Part of the caching feature | Not applicable to local storage | Clearing through the profile screen is pending |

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

The security rules have been verified using 56 passing
automated tests against the local Firestore emulator.

Live deployment and integrated backend verification
must be recorded separately.

Rules implementation: `firestore.rules`

Test implementation:
`tool/firestore_rules_tests/firestore.rules.test.mjs`

## 4. Third-party services

### Firebase Authentication and Cloud Firestore

Firebase provides the planned authentication and
remote database services.

Production Firebase connections use encrypted transport.
Cloud Firestore provides server-side encryption at rest.

The local development emulator is different from the
production environment and may use cleartext connections.

Cleartext HTTP access is explicitly enabled only by the
Android debug manifest:

`android/app/src/debug/AndroidManifest.xml`

Release builds do not enable this debug-only exception.

No production passwords, service-account keys or other
private credentials should be committed to the repository.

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

Opening the external OpenStreetMap link transfers the public
campus coordinates to the map service. External services may
also receive ordinary network request metadata.

## 5. Local storage and offline behaviour

The shared cache contract and Drift implementation retain
at most the 50 newest item reports, ordered by creation date.

The cache limit is defined by `maxCachedItems` in:

`lib/features/feed/domain/item_local_data_source.dart`

The Drift implementation has passed persistence,
cache limit and concurrent update tests. Application-level
integration of the cache is still pending.

The SharedPreferences settings repository persists the
selected theme locally using the `theme_mode` key.

The saved preference is restored when the application
starts, with the system theme used as the default.

The item cache is not a separate upload of device data,
and the theme preference remains local to the device.

The local database does not currently have a verified
application-level encryption mechanism. Information
cached on the device should therefore be treated as
accessible to someone with sufficient device access.

The Clear Cached Data action currently removes
SharedPreferences entries whose keys begin with
`campus_cache_`. It preserves the saved theme preference.

Clearing the Drift item cache through this action is
pending local persistence integration and verification.

Offline report creation and synchronization are deferred.

## 6. Data retention and deletion

The application does not currently provide a complete
account deletion feature or automatic remote data
retention schedule.

The current Firestore security rules prohibit clients
from deleting user profiles, item reports and claim
documents. These restrictions also apply to custodians
accessing Firestore through the client application.

Signing out does not delete remote records.

The current Clear Cached Data action removes local
SharedPreferences cache entries. It does not delete
remote Firestore records or the saved theme preference.

Removal of locally cached item reports through this
action remains pending Drift integration.

A formal retention policy and authorized account and
remote data deletion mechanism remain future improvements.

## 7. Data minimization

The application should avoid collecting unnecessary
personal information.

Users should not include passwords, student identity
numbers, financial information, private addresses,
or unrelated personal details in public item descriptions
or claim messages.

Cloud photo upload is outside the current implementation.
No analytics or advertising integration has been
identified in the current project setup.

## 8. Relevant source files

- `firestore.rules`
- `firebase.json`
- `lib/main.dart`
- `android/app/src/debug/AndroidManifest.xml`
- `lib/features/auth/domain/auth_user.dart`
- `lib/features/feed/domain/item_report.dart`
- `lib/features/feed/domain/item_local_data_source.dart`
- `lib/features/claim/domain/claim_request.dart`
- `lib/features/report_item/presentation/report_item_screen.dart`
- `tool/firestore_rules_tests/firestore.rules.test.mjs`

Additional repository and integration implementation
paths will be documented as the remaining feature PRs
are merged.

## 9. Remaining privacy work

- Verify the deployed Firestore rules.
- Verify real Firebase registration and session recovery.
- Verify role-specific Firestore queries.
- Verify integrated Drift cache and theme persistence
  across application restarts on a device.
- Verify that the Clear Cached Data action removes Drift
  item reports while preserving the saved theme preference
  and remote Firestore records after integration.
- Reverify campus-only lookup restrictions after final
  application integration.
- Establish an appropriate retention and deletion policy.
- Address concurrent claim approval and multi-document
  update consistency during M3 backend integration.

## 10. References

- Firebase Privacy and Security:
  https://firebase.google.com/support/privacy/
- Firebase Security Rules:
  https://firebase.google.com/docs/firestore/security/get-started
- OpenStreetMap Nominatim Usage Policy:
  https://operations.osmfoundation.org/policies/nominatim/
