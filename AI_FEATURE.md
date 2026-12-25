# AI feature: category suggestion

Google ML Kit image labelling runs a custom model on the device. The photo is not
sent to an AI server. The bundled ML Kit base model gave no usable label for our
test items, so we trained our own classifier. See `tool/training/README.md`.

A suggestion needs a confidence of at least 0.8. `other`, weak and invalid values
(NaN, infinity, outside 0 to 1) give no suggestion. The category is never changed
automatically. The consent screen and UI are delivered in F-M2.

## Slow or cancelled requests
The app stops waiting after 10 seconds. A native ML Kit call cannot be cancelled,
so calls run one at a time and late answers are ignored. A waiting request that is
replaced by a newer one is dropped. If a native call never returns, later requests
time out and the user chooses the category manually.

## Limitations
- Trained on a small dataset. Unfamiliar designs may get no suggestion or a wrong one.
- Only calculators, chargers, ID cards and keys are recognised.
- Novel keys with thin ring attachments were misclassified as chargers in testing.
- A mobile phone was once suggested as a calculator.
- ID cards were tested with mock cards only.
- Verified on Android only.

## Independent testing
First custom model, commit `ab00366`, reviewer's device (Android 15):

| Item | Result |
| --- | --- |
| Calculator | 3/3 correct |
| Charger | 0/4 correct |
| Keys | 3/4 correct |
| Mock ID card | 3/7 correct |
| Unrelated objects | 4/5 correctly rejected |

Retrained model, held-out test evaluation (`tool/training/test_results.csv`):

| Item | Held-out score | Notes |
| --- | --- | --- |
| Calculator | 5/5 (100%) | Confidently detected across distinct calculator models |
| Charger | 4/5 (80%) | Major improvement after adding curated phone & PC chargers |
| Mock ID card | 4/5 (80%) | Strong recognition on mock cards; 1 sample below 0.8 threshold |
| Keys | 2/5 (40%) | 2 correct (0.92+), 2 misclassified as chargers, 1 abstention (none) |
| Unrelated objects | 5/5 (100%) | All unrelated items correctly rejected as none |