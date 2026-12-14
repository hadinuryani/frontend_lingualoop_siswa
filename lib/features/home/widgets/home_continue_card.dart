import 'package:material_ui/material_ui.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import 'home_upcoming_tasks_section.dart';

/// Kartu "Lanjutkan" di Beranda, padanan `ContinueCard.jsx` di web React.
class HomeContinueCard extends StatelessWidget {
  final HomeTaskItem? task;
  final ValueChanged<HomeTaskItem>? onStartTask;
  final VoidCallback? onBrowseClasses;

  const HomeContinueCard({
    super.key,
    required this.task,
    this.onStartTask,
    this.onBrowseClasses,
  });

  String _formatTimeLeft(DateTime? deadlineAt) {
    if (deadlineAt == null) return '';
    final Duration diff = deadlineAt.difference(AppSessionStore.instance.serverNow);
    if (diff.isNegative) return 'Tenggat terlewat';
    final int mins = diff.inMinutes;
    final int days = mins ~/ 1440;
    final int hours = (mins % 1440) ~/ 60;
    if (days > 0) {
      return hours > 0 ? 'Sisa $days hari $hours jam' : 'Sisa $days hari';
    }
    if (hours > 0) return 'Sisa $hours jam';
    return 'Sisa ${mins < 1 ? 1 : mins} menit';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    if (task == null) {
      return AppCard(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: <Widget>[
            Icon(
              Icons.check_circle_outline_rounded,
              size: 36,
              color: AppColors.primaryStrong,
            ),
            const SizedBox(height: 10),
            Text(
              'Semua tugas sudah beres!',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tidak ada tugas yang menunggu. Pakai waktunya untuk mengulang materi atau istirahat.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, height: 1.4, color: mutedColor),
            ),
            const SizedBox(height: 14),
            AppButton(
              label: 'Lihat materi kelas',
              isOutlined: true,
              onPressed: onBrowseClasses,
            ),
          ],
        ),
      );
    }

    final HomeTaskItem item = task!;
    final bool urgent = item.isUrgent;
    final String remaining = _formatTimeLeft(item.deadlineAt);
    final Color stripBg = urgent
        ? AppColors.danger.withValues(alpha: isDark ? 0.16 : 0.08)
        : AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.08);
    final Color tagBg = urgent
        ? AppColors.danger.withValues(alpha: 0.14)
        : AppColors.primary.withValues(alpha: 0.14);
    final Color tagFg = urgent ? AppColors.danger : AppColors.primaryStrong;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: stripBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: tagBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Lanjutkan',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: tagFg,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tenggat ${item.deadlineText}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: urgent ? AppColors.danger : titleColor,
                    ),
                  ),
                ),
                if (remaining.isNotEmpty)
                  Text(
                    remaining,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: mutedColor,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurfaceMuted,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.subject,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.typeLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: 'Mulai mengerjakan',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () => onStartTask?.call(item),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
