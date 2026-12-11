import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';

class HomeScheduleItem {
  final String timeRange;
  final String subject;
  final String roomAndTeacher;
  final bool isOngoing;

  const HomeScheduleItem({
    required this.timeRange,
    required this.subject,
    required this.roomAndTeacher,
    this.isOngoing = false,
  });
}

/// Kartu Kalender Mingguan + Jadwal Hari Ini (styling identik sidebar halaman Guru).
class HomeTodayScheduleCard extends StatelessWidget {
  final List<HomeScheduleItem> schedules;
  final VoidCallback? onSeeAllTap;

  const HomeTodayScheduleCard({
    super.key,
    required this.schedules,
    this.onSeeAllTap,
  });

  List<DateTime> _currentWeekDays(DateTime today) {
    final distanceToMonday = today.weekday - DateTime.monday;
    final monday = today.subtract(Duration(days: distanceToMonday));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  String _monthYearLabel(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final today = DateTime.now();
    final weekDays = _currentWeekDays(today);
    const dayLabels = ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN'];

    final titleColor = isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final mutedColor = isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final itemBg = isDark ? AppColors.darkSurface.withValues(alpha: 0.45) : AppColors.lightSurfaceMuted;
    final itemBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Kalender & Bulan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_month_rounded, size: 17, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Jadwal Hari Ini',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              Text(
                _monthYearLabel(today),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.darkText : const Color(0xFF334155),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Strip Kalender Mingguan (identik Kalender Card halaman Guru)
          Row(
            children: List.generate(7, (idx) {
              final date = weekDays[idx];
              final isToday = date.day == today.day &&
                  date.month == today.month &&
                  date.year == today.year;

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      dayLabels[idx],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isToday ? AppColors.primary : Colors.transparent,
                      ),
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isToday ? Colors.white : titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 16),
          Divider(height: 1, color: itemBorder),
          const SizedBox(height: 14),

          // Daftar Slot Pelajaran Hari Ini
          if (schedules.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: itemBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Tidak ada jadwal pelajaran hari ini',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: mutedColor,
                ),
              ),
            )
          else
            Column(
              children: List.generate(schedules.length, (idx) {
                final sched = schedules[idx];
                return Padding(
                  padding: EdgeInsets.only(bottom: idx == schedules.length - 1 ? 0 : 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: itemBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sched.isOngoing
                            ? AppColors.primary.withValues(alpha: 0.5)
                            : itemBorder,
                      ),
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sched.timeRange,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: sched.isOngoing ? AppColors.primary : mutedColor,
                              ),
                            ),
                            if (sched.isOngoing) ...[
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Berlangsung',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                sched.subject,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                sched.roomAndTeacher,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: mutedColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),

          const SizedBox(height: 14),

          // Tombol "Lihat Semua Jadwal" (identik tombol bg-primary/10 text-primary halaman Guru)
          SizedBox(
            width: double.infinity,
            child: Material(
              color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.10),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onSeeAllTap,
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 11),
                  child: Text(
                    'Lihat Semua Jadwal',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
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
}
