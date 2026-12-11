import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';
import '../models/grade_models.dart';

/// Kartu accordion satu mata pelajaran beserta rincian nilai komponennya.
class SubjectGradeCard extends StatelessWidget {
  final SubjectGradeSummary subject;
  final bool isExpanded;
  final VoidCallback onToggle;

  const SubjectGradeCard({
    super.key,
    required this.subject,
    required this.isExpanded,
    required this.onToggle,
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
    final Color statusColor =
        subject.isAboveKkm ? AppColors.primaryStrong : AppColors.danger;

    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: isExpanded ? AppColors.primary : null,
      child: Column(
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.lightSurfaceMuted,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Icon(
                      subject.icon,
                      color: AppColors.primaryStrong,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          subject.subjectName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${subject.teacherName} • ${subject.assessments.length} penilaian',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    subject.isAboveKkm ? 'Tuntas' : '< KKM',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: isExpanded ? AppColors.primaryStrong : mutedColor,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...<Widget>[
            Divider(height: 1, color: borderColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Rata-rata Mapel • Predikat ${subject.predicate}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tugas ${subject.tugasAvg.toStringAsFixed(0)}  •  Kuis ${subject.kuisAvg.toStringAsFixed(0)}  •  UTS ${subject.utsScore?.toStringAsFixed(0) ?? '-'}  •  UAS ${subject.uasScore?.toStringAsFixed(0) ?? '-'}',
                              style: TextStyle(fontSize: 12, color: mutedColor),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        subject.averageScore.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                  if (subject.assessments.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    Divider(height: 1, color: borderColor),
                    const SizedBox(height: 12),
                    Text(
                      'Rincian Penilaian (${subject.assessments.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...List<Widget>.generate(subject.assessments.length,
                        (int idx) {
                      final GradeAssessmentItem item =
                          subject.assessments[idx];
                      final bool passed = item.score >= subject.kkm;
                      return Column(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${item.category} • ${item.date}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: mutedColor,
                                        ),
                                      ),
                                      if (item.teacherNote != null) ...<Widget>[
                                        const SizedBox(height: 4),
                                        Text(
                                          item.teacherNote!,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontStyle: FontStyle.italic,
                                            color: mutedColor,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  item.score.toStringAsFixed(0),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: passed
                                        ? AppColors.primaryStrong
                                        : AppColors.danger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (idx < subject.assessments.length - 1)
                            Divider(height: 1, color: borderColor),
                        ],
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
