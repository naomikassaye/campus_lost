# F-M4: moving existing data to the new rules

Deploy the Firestore rules, Storage rules and app build together. An older
build cannot approve claims under the new rules.

## Existing custodians

The `role` field no longer grants anything. Before or right after deployment,
a project administrator:

1. Lists `users` documents with `role == "custodian"` in the Firebase console
   and confirms each person should still be a custodian.
2. Runs `node tool/admin/set_custodian.mjs <email> --production` for each
   (setup is described at the top of the script).
3. Asks each custodian to sign out and sign in again.

Do not grant the claim to a profile just because it says custodian.

## Existing claims with random IDs

No data is rewritten.

- Custodians can approve or reject them as before.
- The app finds them and refuses a second claim by the same user for that item.
- Limit: the rules cannot query, so a modified client could create one new
  claim with the new ID beside an old one. Only one claim can ever be approved.
  Custodians should reject the extra claim.

Check the production `claims` collection before deployment. If it is empty,
this limit does not apply.

## Existing items

| Stored status | What happens |
| --- | --- |
| open | Custodian must confirm receipt before approving any claim |
| held | Claims can be approved |
| claimed | Can be marked returned. No approval record is created for it |
| returned | No change |

## Existing accounts and email verification

Firestore and Storage now require a verified address.

- At the next app start an unverified account sees **Verify your email** and
  taps **Resend verification email**. Its profile and data are unchanged.
- Custodians must verify too. Tell them before deployment.
- A user who cannot receive mail at the address loses access until they can.
  An administrator should not mark an address verified without confirming
  who owns it.

Before deploying, register one real AAU address in production and confirm
that the email arrives (also check spam) and that the link works. If it does
not arrive, do not deploy these rules.

## Accounts outside @aau.edu.et

They lose access to Firestore data and Storage photos. The app also signs them
out at sign-in or session restore and clears its item cache. Drafts and data
kept by the Firebase SDK are not erased.
