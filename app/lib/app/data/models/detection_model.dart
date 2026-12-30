import 'package:material_ui/material_ui.dart';

/// Normalized bounding box `[0.0..1.0]` directly matching YOLOv10 output
/// and `detection_words.bbox_x/y/w/h` in `database/snaplingua_v2.sql`.
class NormalizedRect {
  const NormalizedRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Left coordinate normalized by image width (`0..1`).
  final double x;

  /// Top coordinate normalized by image height (`0..1`).
  final double y;

  /// Box width normalized by image width (`0..1`).
  final double width;

  /// Box height normalized by image height (`0..1`).
  final double height;

  /// Converts YOLO center format `(cx, cy, w, h)` to top-left `(x, y, w, h)`.
  factory NormalizedRect.fromCenter({
    required double cx,
    required double cy,
    required double width,
    required double height,
  }) {
    return NormalizedRect(
      x: (cx - width / 2).clamp(0.0, 1.0),
      y: (cy - height / 2).clamp(0.0, 1.0),
      width: width.clamp(0.0, 1.0),
      height: height.clamp(0.0, 1.0),
    );
  }

  Rect toPixelRect(Size size) {
    final double left = (x * size.width).clamp(0.0, size.width);
    final double top = (y * size.height).clamp(0.0, size.height);
    final double right = ((x + width) * size.width).clamp(left, size.width);
    final double bottom = ((y + height) * size.height).clamp(top, size.height);
    return Rect.fromLTRB(left, top, right, bottom);
  }

  Map<String, double> toSqlMap() => {
        'bbox_x': x,
        'bbox_y': y,
        'bbox_w': width,
        'bbox_h': height,
      };
}

/// One detected object returned by YOLOv10 and enriched from the dictionary.
class DetectedObject {
  const DetectedObject({
    required this.id,
    required this.label,
    required this.confidence,
    required this.bbox,
    required this.ipa,
    required this.meaningVi,
    this.exampleEn,
    this.exampleVi,
    this.audioUrl,
    this.selected = false,
    this.topic,
    this.boxColor,
  });

  final String id;

  /// Raw YOLO class label (matches `model_labels.label` / `dictionary_words.headword`).
  final String label;

  /// Confidence score in `[0.0..1.0]`.
  final double confidence;

  final NormalizedRect bbox;

  final String ipa;
  final String meaningVi;
  final String? exampleEn;
  final String? exampleVi;
  final String? audioUrl;

  final bool selected;
  final String? topic;
  final Color? boxColor;

  String get confidenceLabel => confidence.toStringAsFixed(2);

  DetectedObject copyWith({
    bool? selected,
    String? topic,
    bool clearTopic = false,
    Color? boxColor,
  }) {
    return DetectedObject(
      id: id,
      label: label,
      confidence: confidence,
      bbox: bbox,
      ipa: ipa,
      meaningVi: meaningVi,
      exampleEn: exampleEn,
      exampleVi: exampleVi,
      audioUrl: audioUrl,
      selected: selected ?? this.selected,
      topic: clearTopic ? null : (topic ?? this.topic),
      boxColor: boxColor ?? this.boxColor,
    );
  }

  factory DetectedObject.fromJson(Map<String, dynamic> json) {
    return DetectedObject(
      id: (json['id'] ?? json['detection_word_id'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
      confidence: _toDouble(json['confidence']),
      bbox: NormalizedRect(
        x: _toDouble(json['bbox_x']),
        y: _toDouble(json['bbox_y']),
        width: _toDouble(json['bbox_w'], fallback: 0.3),
        height: _toDouble(json['bbox_h'], fallback: 0.3),
      ),
      ipa: (json['ipa'] ?? '').toString(),
      meaningVi: (json['meaning_vi'] ?? '').toString(),
      exampleEn: json['example_en']?.toString(),
      exampleVi: json['example_vi']?.toString(),
      audioUrl: json['audio_url']?.toString(),
      selected: json['selected'] == true,
      topic: json['topic']?.toString(),
    );
  }

  Map<String, dynamic> toSqlPayload() => {
        'label': label,
        'confidence': confidence,
        ...bbox.toSqlMap(),
        'selected': selected,
        'topic': topic,
      };
}

/// Complete detection output for a captured or picked image.
class DetectionResult {
  const DetectionResult({
    this.imagePath,
    this.imageAsset,
    this.modelVersion = 'yolov10n-mock',
    this.imageWidth = 1080,
    this.imageHeight = 1080,
    required this.objects,
  });

  /// Local file path returned by `camera` or `image_picker` (when integrated).
  final String? imagePath;

  /// Optional bundled asset path used for demos/tests.
  final String? imageAsset;

  /// Model identifier saved to `detections.model_version` (e.g. `yolov10n-tflite`).
  final String modelVersion;

  final int imageWidth;
  final int imageHeight;
  final List<DetectedObject> objects;

  static const DetectionResult sample = DetectionResult(
    modelVersion: 'yolov10n-mock',
    objects: [
      DetectedObject(
        id: 'det_giraffe',
        label: 'giraffe',
        confidence: 0.96,
        bbox: NormalizedRect(x: 0.31, y: 0.16, width: 0.69, height: 0.84),
        ipa: '/dʒəˈrɑːf/',
        meaningVi: 'hươu cao cổ',
        selected: false,
        boxColor: Color(0xFF2DD4BF),
      ),
      DetectedObject(
        id: 'det_zebra',
        label: 'zebra',
        confidence: 0.94,
        bbox: NormalizedRect(x: 0.0, y: 0.66, width: 0.25, height: 0.34),
        ipa: "/'zebrə/",
        meaningVi: 'ngựa vằn',
        selected: true,
        topic: 'động vật',
        boxColor: Color(0xFF5D76E8),
      ),
    ],
  );
}

double _toDouble(dynamic value, {double fallback = 0.0}) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}
