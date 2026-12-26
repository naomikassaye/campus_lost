# AI feature: category suggestion

On the Report Item screen, CampusLost can suggest a category from the chosen photo.
Google ML Kit image labelling (`google_mlkit_image_labeling` 1.0.3) runs our own
bundled TensorFlow Lite model, `assets/ml/item_classifier.tflite`, on the device.
The photo is not sent to an AI server. The ML Kit base model gave no usable label
for our test items, so we trained a classifier. See `tool/training/README.md`.

## How it fits together

    CategorySuggestionSection (widget)
      -> aiConsentProvider and imageLabellingProvider (Riverpod)
      -> ImageLabellingService (interface)
      -> MlKitImageLabellingService -> bundled model

## Input and output
Input is the local photo only. No name, email, claim or location is used.
Model classes are calculator, charger, id_card, key and other. A suggestion needs
a confidence of at least 0.8. `other`, weak and invalid values give no suggestion.

## Consent
- The section appears only after a photo is chosen. It explains the analysis first.
- Nothing is analysed until the user taps **Suggest category**.
- **Not now** declines. **Turn off AI** withdraws and removes the suggestion.
- Consent covers one photo, is held in memory only and is asked again for a new photo.
- Labels are not saved in this version.

Photo upload is separate from AI analysis. Declining AI does not block a photo or a
report, and accepting AI does not upload anything.

## The user stays in control
The category changes only when the user taps **Use**. The user can dismiss the
suggestion or change the dropdown at any time. AI never submits a report.

## Slow, refused and wrong answers
| Case | What the user sees |
| --- | --- |
| Slow | Progress with Cancel. After 10 seconds, a message with Retry. |
| Unreadable photo | Asked to try another photo or choose manually. |
| Model unavailable | Told AI is not available; chooses manually. |
| Analysis failed | Message with Retry. |
| Weak or unknown label | "No suggestion"; chooses manually. |
| Wrong category | Dismisses it or changes the dropdown. |
| Photo changed, AI off or report being submitted | Late answers are ignored. |

A native ML Kit call cannot be cancelled. Calls run one at a time, so if one never
returns, later requests time out and the user chooses manually.

## Tests
Widget and provider tests use a fake service in `test/features/image_labelling/`.
Run `flutter test test/features/image_labelling`.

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
| Calculator | 5/5 (100%) | Detected across distinct calculator models |
| Charger | 4/5 (80%) | Improved after adding phone and PC chargers |
| Mock ID card | 4/5 (80%) | 1 sample below the 0.8 threshold |
| Keys | 2/5 (40%) | 2 correct, 2 misclassified as chargers, 1 no suggestion |
| Unrelated objects | 5/5 (100%) | All rejected |
