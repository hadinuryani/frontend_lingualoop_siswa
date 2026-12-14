import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';
import '../../grades/models/grade_models.dart';

/// Tab Nilai pada Detail Kelas, padanan `GradebookTab.jsx` di web React.
class ClassGradesTab extends StatelessWidget {
  final SubjectGradeSummary? subjectGrade;
  final int fallbackKkm;

  const ClassGradesTab({
    super.key,
    required this.subjectGrade,
    this.fallbackKkm = 75,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final int kkm = subjectGrade?.kkm ?? fallbackKkm;
    final List<GradeAssessmentItem> items =
        subjectGrade?.assessments ?? const <GradeAssessmentItem>[];
    final double? avg =
        (subjectGrade != null && items.isNotEmpty)
            ? subjectGrade!.averageScore
            : null;
    final bool isPassing = avg != null && avg >= kkm;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'RATA-RATA KELAS INI',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: bodyColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            avg == null ? '–' : avg.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '/ 100',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: bodyColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (avg != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (isPassing ? AppColors.success : AppColors.danger)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isPassing ? 'Di atas KKM $kkm' : 'Di bawah KKM $kkm',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: isPassing
                              ? AppColors.primaryStrong
                              : AppColors.danger,
                        ),
                      ),
                    ),
                ],
              ),
              if (avg != null) ...<Widget>[
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (avg / 100).clamp(0.0, 1.0),
                    minHeight: 7,
                    backgroundColor: borderColor,
                    color: isPassing ? AppColors.primary : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Batas ketuntasan (KKM): $kkm · Dihitung dari ${items.length} penilaian',
                  style: TextStyle(fontSize: 12, color: bodyColor),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
            child: Column(
              children: <Widget>[
                Icon(Icons.assignment_turned_in_outlined,
                    size: 32, color: bodyColor),
                const SizedBox(height: 8),
                Text(
                  'Belum ada nilai tercatat',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nilai kuis, tugas harian, dan ujian yang sudah dinilai guru akan muncul di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: bodyColor),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List<Widget>.generate(items.length, (int i) {
                final GradeAssessmentItem g = items[i];
                final bool passed = g.score >= kkm;
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: i == 0
                        ? null
                        : Border(top: BorderSide(color: borderColor)),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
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
                                    g.category,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Maks. ${g.maxScore} poin',
                                  style:
                                      TextStyle(fontSize: 11, color: bodyColor),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              g.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            g.score.toStringAsFixed(
                              g.score.truncateToDouble() == g.score ? 0 : 1,
                            ),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            passed ? 'Tuntas' : 'Remedial',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: passed
                                  ? AppColors.primaryStrong
                                  : AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}
