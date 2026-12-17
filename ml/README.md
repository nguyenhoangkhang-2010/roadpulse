# ml/

Training and export code for the on-device road-damage detector.

Planned for phase 1b:

1. Start from the public RDD2022 road-damage dataset, plus a few hundred frames recorded on Vietnamese roads.
2. Fine-tune a small YOLO model (nano size) with Ultralytics.
3. Export to `.tflite` (Android) and Core ML (iOS), then load it in `apps/mobile`.

Datasets and model weights stay out of git (see `.gitignore`). Publish them to Hugging Face Hub or track them with DVC, and keep only the download and training scripts here.
