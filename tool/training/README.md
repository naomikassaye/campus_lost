# Training the item classifier

Notebook: `train_item_classifier.ipynb` (run in Google Colab, Runtime > Run all).

Class order (model output index): 0 calculator, 1 charger, 2 id_card, 3 key, 4 other.
The app list `itemModelLabels` must match; `model_classes_test.dart` checks this.

## Inputs
- One or more videos per class, named after the class.
- Optional own training photos, named after the class.
- Held-out photos named `test_<class>_NN.jpg`, of objects not used for training.
- Web pictures of chargers and phones or mice, downloaded from Wikimedia Commons.

Own videos and photos are not committed. `dataset_manifest.csv` records each file's
name, use and SHA-256. `image_sources.csv` records each web picture's page and licence.
Web search results change over time, so a new run may not use the same pictures.

## Outputs
Put `item_classifier.tflite` in `assets/ml/` and the three CSV files in this folder.
The model is MobileNetV2 (alpha 0.75) with 224 x 224 uint8 input, quantized.
