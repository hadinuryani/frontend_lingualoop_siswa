import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';

/// Kartu "Ringkasan Nilai" di Beranda, padanan `GradeSummary.jsx` di web React.
class HomeGradeSummaryCard extends StatelessWidget {
  final double? average;
  final int kkm;
  final int passedCount;
  final int totalCount;
  final String? lowestSubjectName;
  final double? lowestScore;
  final VoidCallback? onDetailTap;

  const HomeGradeSummaryCard({
    super.key,
    required this.average,
    this.kkm = 75,
    this.passedCount = 0,
    this.totalCount = 0,
    this.lowestSubjectName,
    this.lowestScore,
    this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final bool needsAttention = lowestSubjectName != null &&
        lowestScore != null &&
        lowestScore! < kkm + 5;
    final String avgText = average == null ? '–' : average!.toStringAsFixed(1);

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
                    Icons.emoji_events_outlined,
                    size: 16,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Ringkasan Nilai',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: onDetailTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryStrong,
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 16),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                avgText,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: titleColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'rata-rata semester',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '$passedCount dari $totalCount mapel di atas KKM $kkm',
            style: TextStyle(fontSize: 12, color: mutedColor),
          ),
          if (needsAttention) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.warning.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                'Perlu perhatian: $lowestSubjectName (${lowestScore!.toStringAsFixed(1)})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.warning : const Color(0xFF92400E),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
