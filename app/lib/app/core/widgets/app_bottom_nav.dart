import 'package:material_ui/material_ui.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.onCameraTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback? onCameraTap;

  static const Color _activeColor = Color(0xFF0088FF);
  static const Color _inactiveColor = Color(0xFF4B5563);
  static const Color _cameraBodyColor = Color(0xFF1F234A);

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return SizedBox(
      height: 82 + bottomInset,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 66 + bottomInset,
            padding: EdgeInsets.only(bottom: bottomInset),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0088FF).withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                _buildTabItem(index: 0, icon: Icons.home_rounded),
                _buildTabItem(index: 1, icon: Icons.style_rounded),
                const SizedBox(width: 80),
                _buildTabItem(index: 2, icon: Icons.grid_view_rounded),
                _buildTabItem(index: 3, icon: Icons.person_rounded),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: GestureDetector(
              onTap: onCameraTap,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 48,
                  height: 32,
                  padding: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    color: _cameraBodyColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem({
    required int index,
    required IconData icon,
  }) {
    final bool isActive = index == currentIndex;
    return Expanded(
      child: InkWell(
        onTap: () => onTabSelected(index),
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 66,
          child: Icon(
            icon,
            size: 27,
            color: isActive ? _activeColor : _inactiveColor,
          ),
        ),
      ),
    );
  }
}
