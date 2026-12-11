import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../models/class_models.dart';

/// Tab Tugas & Kuis pada detail kelas dengan status 3 warna bersih.
class ClassAssignmentsTab extends StatelessWidget {
  final List<ClassAssignmentItem> assignments;
  final ValueChanged<ClassAssignmentItem> onOpenAssignment;

  const ClassAssignmentsTab({
    super.key,
    required this.assignments,
    required this.onOpenAssignment,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    if (assignments.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Center(
            child: Text(
              'Belum ada tugas atau kuis di kelas ini.',
              style: TextStyle(fontSize: 13, color: bodyColor),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: assignments.length,
      itemBuilder: (BuildContext context, int index) {
        final ClassAssignmentItem item = assignments[index];
        final bool isActive = item.status == 'active';
        final bool isGraded = item.status == 'graded';

        final String statusText = isActive
            ? 'Aktif'
            : (isGraded
                ? 'Dinilai${item.score != null ? ' (${item.score})' : ''}'
                : 'Terkumpul');
        final Color statusColor =
            isActive ? AppColors.danger : AppColors.primaryStrong;
        final String buttonLabel =
            isActive ? 'Kerjakan Sekarang' : 'Lihat Detail';

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${item.typeLabel} • ${item.questionTypeLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: bodyColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Batas ${item.deadlineText} • ${item.durationMinutes} menit • ${item.totalQuestions} soal',
                  style: TextStyle(fontSize: 12, color: bodyColor),
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: buttonLabel,
                  isOutlined: !isActive,
                  icon: isActive
                      ? Icons.play_arrow_rounded
                      : Icons.visibility_outlined,
                  onPressed: () => onOpenAssignment(item),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
