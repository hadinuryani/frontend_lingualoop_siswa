import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';

/// Header ringkas halaman Jadwal Pelajaran (gaya clean neutral card).
class ScheduleBanner extends StatelessWidget {
  final String academicYear;
  final String className;

  const ScheduleBanner({
    super.key,
    required this.academicYear,
    required this.className,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              size: 22,
              color: AppColors.primaryStrong,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Tahun Pelajaran $academicYear • Kelas $className',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryStrong,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Jadwal Pelajaran',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pantau jadwal tatap muka mingguan dan agenda akademik.',
                  style: TextStyle(
                    fontSize: 12,
                    color: bodyColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
