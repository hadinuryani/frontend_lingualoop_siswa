import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';
import 'home_today_schedule_card.dart';

/// Kartu "Kelas Berikutnya / Sedang Berlangsung", padanan `NextSessionCard.jsx`.
class HomeNextSessionCard extends StatelessWidget {
  final List<HomeScheduleItem> schedules;
  final VoidCallback? onOpenSchedule;

  const HomeNextSessionCard({
    super.key,
    required this.schedules,
    this.onOpenSchedule,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    if (schedules.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: AppColors.primaryStrong,
                ),
                const SizedBox(width: 8),
                Text(
                  'Kelas Berikutnya',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.lightSurfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Belum ada jadwal pelajaran hari ini.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
            ),
          ],
        ),
      );
    }

    final int activeIdx = schedules.indexWhere((HomeScheduleItem s) => s.isOngoing);
    final int currentIdx = activeIdx >= 0 ? activeIdx : 0;
    final HomeScheduleItem current = schedules[currentIdx];
    final HomeScheduleItem? following =
        currentIdx + 1 < schedules.length ? schedules[currentIdx + 1] : null;
    final String startTime =
        current.timeRange.split('-').first.trim();

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.primaryStrong,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    current.isOngoing ? 'Sedang Berlangsung' : 'Kelas Berikutnya',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              if (current.isOngoing)
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryStrong,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            current.isOngoing
                ? 'Sesi sedang berlangsung (${current.timeRange})'
                : 'Jadwal terdekat pukul $startTime WIB',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryStrong,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface
                  : AppColors.lightSurfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        startTime.isEmpty ? '07:00' : startTime,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryStrong,
                        ),
                      ),
                      const Text(
                        'WIB',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryStrong,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        current.subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        current.roomAndTeacher,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: mutedColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  following != null
                      ? 'Setelahnya: ${following.subject}'
                      : 'Sesi terakhir hari itu',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: mutedColor),
                ),
              ),
              TextButton(
                onPressed: onOpenSchedule,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Jadwal',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
