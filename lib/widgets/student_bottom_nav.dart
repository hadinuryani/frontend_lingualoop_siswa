import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

class StudentNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const StudentNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Bottom navigation bar siswa dengan gaya identik `TeacherBottomNav.jsx` di web React:
/// - Background putih (light) / zinc-950 (dark)
/// - Border atas + sudut atas membulat `rounded-t-2xl` (radius 16)
/// - Item aktif berwarna primary (#3EAFB5) dengan label bold 11px
/// - Mendukung hide/show halus saat scroll seperti versi web mobile
class StudentBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<StudentNavItem> items;
  final bool isVisible;

  const StudentBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0);
    final inactiveColor = isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
      offset: isVisible ? Offset.zero : const Offset(0, 1),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                top: BorderSide(color: borderColor, width: 1),
                left: BorderSide(color: borderColor, width: 1),
                right: BorderSide(color: borderColor, width: 1),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final double itemWidth =
                        items.isEmpty ? 0 : constraints.maxWidth / items.length;
                    final Color activePillColor = isDark
                        ? AppColors.primary.withValues(alpha: 0.16)
                        : AppColors.primaryLight;

                    return Stack(
                      children: [
                        if (items.isNotEmpty)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            left: currentIndex * itemWidth,
                            top: 0,
                            bottom: 0,
                            width: itemWidth,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: activePillColor,
                                ),
                              ),
                            ),
                          ),
                        Row(
                          children: List.generate(items.length, (index) {
                            final item = items[index];
                            final isActive = index == currentIndex;

                            return Expanded(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => onTap(index),
                                  borderRadius: BorderRadius.circular(12),
                                  splashColor:
                                      AppColors.primary.withValues(alpha: 0.12),
                                  highlightColor:
                                      AppColors.primary.withValues(alpha: 0.06),
                                  child: Container(
                                    constraints:
                                        const BoxConstraints(minHeight: 58),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 8,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          height: 32,
                                          width: 40,
                                          child: Center(
                                            child: AnimatedScale(
                                              duration: const Duration(
                                                  milliseconds: 220),
                                              curve: Curves.easeOutCubic,
                                              scale: isActive ? 1.08 : 1.0,
                                              child: Icon(
                                                isActive
                                                    ? item.activeIcon
                                                    : item.icon,
                                                size: 21,
                                                color: isActive
                                                    ? AppColors.primary
                                                    : inactiveColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        AnimatedDefaultTextStyle(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          curve: Curves.easeOutCubic,
                                          style: TextStyle(
                                            fontSize: 11,
                                            height: 1.0,
                                            fontWeight: isActive
                                                ? FontWeight.w700
                                                : FontWeight.w600,
                                            color: isActive
                                                ? AppColors.primary
                                                : inactiveColor,
                                          ),
                                          child: Text(
                                            item.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
      ),
    ),
    ),
    );
  }
}
