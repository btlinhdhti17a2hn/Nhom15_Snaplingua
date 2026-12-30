import 'package:material_ui/material_ui.dart';

/// Reusable pronunciation speaker button (ready to wire to TTS or audio URLs).
class AudioButton extends StatelessWidget {
  const AudioButton({
    super.key,
    this.onPressed,
    this.color = const Color(0xFF4F8FF7),
    this.size = 28,
    this.tooltip = 'Nghe phát âm',
  });

  final VoidCallback? onPressed;
  final Color color;
  final double size;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () {},
      tooltip: tooltip,
      icon: Icon(
        Icons.volume_up_outlined,
        color: color,
        size: size,
      ),
    );
  }
}
