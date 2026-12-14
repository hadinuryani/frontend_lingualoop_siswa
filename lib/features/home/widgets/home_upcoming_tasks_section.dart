import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';

class HomeTaskItem {
  final String id;
  final String classId;
  final String subjectId;
  final String title;
  final String subject;
  final String typeLabel;
  final String submissionType;
  final int questionsCount;
  final String deadlineText;
  final DateTime? deadlineAt;
  final bool isUrgent;

  const HomeTaskItem({
    this.id = '',
    this.classId = '',
    this.subjectId = '',
    required this.title,
    required this.subject,
    required this.typeLabel,
    this.submissionType = 'FILE',
    this.questionsCount = 0,
    required this.deadlineText,
    this.deadlineAt,
    this.isUrgent = false,
  });
}

/// Daftar Tugas & Ujian Aktif dengan tampilan editorial bersih tanpa tumpukan badge.
class HomeUpcomingTasksSection extends StatelessWidget {
  final List<HomeTaskItem> tasks;
  final ValueChanged<HomeTaskItem>? onTaskTap;
  final VoidCallback? onSeeAllTap;

  const HomeUpcomingTasksSection({
    super.key,
    required this.tasks,
    this.onTaskTap,
    this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Tugas & Ujian Aktif',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            TextButton(
              onPressed: onSeeAllTap,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
              child: const Text(
                'Buka Kelas ›',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...tasks.map((HomeTaskItem task) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(15),
              onTap: onTaskTap != null ? () => onTaskTap!(task) : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${task.subject} • ${task.typeLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: mutedColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (task.isUrgent) ...<Widget>[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        task.deadlineText,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              task.isUrgent ? FontWeight.w700 : FontWeight.w500,
                          color: task.isUrgent ? AppColors.danger : mutedColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: mutedColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
