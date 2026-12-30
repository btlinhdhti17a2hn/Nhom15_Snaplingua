import '../models/detection_model.dart';

/// Abstraction for AI object detection (designed for drop-in YOLOv10 TFLite).
///
/// To integrate **YOLOv10** later:
/// 1. Place `yolov10n.tflite` and `labels.txt` in `assets/ml/` and register
///    `- assets/ml/` in `pubspec.yaml`.
/// 2. Add `tflite_flutter` (and `image` / `camera` / `image_picker`).
/// 3. Create `YoloV10TfliteDetectionService implements ObjectDetectionService`:
///    - Load interpreter in [initialize] from `assets/ml/yolov10n.tflite`.
///    - Resize input image to `640×640`, run inference, filter by confidence
///      threshold (e.g. `>= 0.40`), apply NMS if your exported graph isn't
///      end-to-end.
///    - Map each raw class label through your dictionary repository/API
///      (`model_labels` → `dictionary_words`) to populate `ipa` & `meaningVi`.
///    - Return `DetectionResult(imagePath: imagePath, modelVersion: 'yolov10n', objects: ...)`.
/// 4. Pass `detectionService: YoloV10TfliteDetectionService()` into `CameraView`
///    with **zero changes** to `CameraView` or `DetectionResultView`.
abstract class ObjectDetectionService {
  String get modelVersion;

  Future<void> initialize();

  Future<DetectionResult> detectFromImagePath(String imagePath);

  Future<void> dispose();
}

/// Default mock implementation used until the YOLOv10 `.tflite` model is added.
class MockYoloDetectionService implements ObjectDetectionService {
  const MockYoloDetectionService({
    this.simulatedDelay = const Duration(milliseconds: 500),
    this.sampleResult = DetectionResult.sample,
  });

  final Duration simulatedDelay;
  final DetectionResult sampleResult;

  @override
  String get modelVersion => 'yolov10n-mock';

  @override
  Future<void> initialize() async {}

  @override
  Future<DetectionResult> detectFromImagePath(String imagePath) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    return DetectionResult(
      imagePath: imagePath.isEmpty ? null : imagePath,
      imageAsset: sampleResult.imageAsset,
      modelVersion: modelVersion,
      imageWidth: sampleResult.imageWidth,
      imageHeight: sampleResult.imageHeight,
      objects: sampleResult.objects,
    );
  }

  @override
  Future<void> dispose() async {}
}
