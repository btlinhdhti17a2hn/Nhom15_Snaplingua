import 'package:material_ui/material_ui.dart';

import '../../data/models/detection_model.dart';
import '../../data/services/detection_service.dart';
import 'detection_result_view.dart';

export '../../data/models/detection_model.dart';
export '../../data/services/detection_service.dart';

/// Camera capture screen ready to plug in `camera` / `image_picker` and
/// a real `YoloV10TfliteDetectionService` later.
class CameraView extends StatefulWidget {
  const CameraView({
    super.key,
    this.detectionService,
    this.onPickFromGallery,
    this.onCaptureImagePath,
    this.onSaveWords,
    this.onSaveAndPost,
  });

  /// Swap with your YOLOv10 TFLite service implementation later.
  final ObjectDetectionService? detectionService;

  /// Hook for `image_picker` to return a local gallery photo path.
  final Future<String?> Function()? onPickFromGallery;

  /// Hook for `camera` controller to capture a photo and return its path.
  final Future<String?> Function()? onCaptureImagePath;

  final ValueChanged<List<DetectedObject>>? onSaveWords;
  final ValueChanged<List<DetectedObject>>? onSaveAndPost;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  static const Color _primary = Color(0xFF0088FF);
  static const Color _accentTeal = Color(0xFF2DD4BF);

  late final ObjectDetectionService _service;
  bool _flashOn = false;
  bool _isDetecting = false;

  @override
  void initState() {
    super.initState();
    _service = widget.detectionService ?? const MockYoloDetectionService();
    _service.initialize();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _captureAndDetect() async {
    if (_isDetecting) return;
    setState(() => _isDetecting = true);
    try {
      final String? capturedPath = widget.onCaptureImagePath != null
          ? await widget.onCaptureImagePath!()
          : '';
      if (capturedPath == null || !mounted) {
        setState(() => _isDetecting = false);
        return;
      }
      final DetectionResult result =
          await _service.detectFromImagePath(capturedPath);
      if (!mounted) return;
      setState(() => _isDetecting = false);
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DetectionResultView(
            result: result,
            onSaveWords: widget.onSaveWords,
            onSaveAndPost: widget.onSaveAndPost,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDetecting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Không nhận diện được ảnh, bạn thử lại nhé.'),
        ),
      );
    }
  }

  Future<void> _pickGalleryAndDetect() async {
    if (_isDetecting) return;
    setState(() => _isDetecting = true);
    try {
      final String? pickedPath = widget.onPickFromGallery != null
          ? await widget.onPickFromGallery!()
          : '';
      if (pickedPath == null || !mounted) {
        setState(() => _isDetecting = false);
        return;
      }
      final DetectionResult result =
          await _service.detectFromImagePath(pickedPath);
      if (!mounted) return;
      setState(() => _isDetecting = false);
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DetectionResultView(
            result: result,
            onSaveWords: widget.onSaveWords,
            onSaveAndPost: widget.onSaveAndPost,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDetecting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không mở được thư viện ảnh.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1726),
      body: Stack(
        children: [
          // Placeholder for CameraPreview(controller) once `camera` plugin is added.
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF152238),
                    Color(0xFF0B1220),
                  ],
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.photo_camera_outlined,
                      size: 64,
                      color: Color(0x55FFFFFF),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Sẵn sàng gắn camera & YOLOv10',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0x88FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Viewfinder corner brackets
          Center(
            child: SizedBox(
              width: 268,
              height: 268,
              child: CustomPaint(
                painter: _ScanFramePainter(color: _accentTeal),
              ),
            ),
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _circleIconButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                    tooltip: 'Quay lại',
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Đưa vật thể vào khung hình',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _circleIconButton(
                    icon: _flashOn
                        ? Icons.flash_on_rounded
                        : Icons.flash_off_rounded,
                    onTap: () => setState(() => _flashOn = !_flashOn),
                    tooltip: 'Đèn flash',
                  ),
                ],
              ),
            ),
          ),

          // Bottom capture controls
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _circleIconButton(
                      icon: Icons.photo_library_rounded,
                      onTap: _pickGalleryAndDetect,
                      tooltip: 'Chọn ảnh từ thư viện',
                      size: 52,
                    ),
                    GestureDetector(
                      onTap: _captureAndDetect,
                      child: Container(
                        width: 78,
                        height: 78,
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _isDetecting ? _accentTeal : _primary,
                            shape: BoxShape.circle,
                          ),
                          child: _isDetecting
                              ? const Padding(
                                  padding: EdgeInsets.all(18),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 52, height: 52),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
    double size = 44,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  const _ScanFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double len = 34;
    const double r = 18;
    final double w = size.width;
    final double h = size.height;

    final Path path = Path()
      // Top-left
      ..moveTo(0, len)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(len, 0)
      // Top-right
      ..moveTo(w - len, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, len)
      // Bottom-left
      ..moveTo(0, h - len)
      ..lineTo(0, h - r)
      ..quadraticBezierTo(0, h, r, h)
      ..lineTo(len, h)
      // Bottom-right
      ..moveTo(w - len, h)
      ..lineTo(w - r, h)
      ..quadraticBezierTo(w, h, w, h - r)
      ..lineTo(w, h - len);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ScanFramePainter oldDelegate) =>
      oldDelegate.color != color;
}
