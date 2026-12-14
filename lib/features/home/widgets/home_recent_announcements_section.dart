import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';

class HomeAnnouncementItem {
  final String id;
  final String classId;
  final String subjectId;
  final String subjectClassId;
  final String teacherName;
  final String subjectName;
  final String dateLabel;
  final String content;

  const HomeAnnouncementItem({
    this.id = '',
    this.classId = '',
    this.subjectId = '',
    this.subjectClassId = '',
    required this.teacherName,
    required this.subjectName,
    required this.dateLabel,
    required this.content,
  });
}

/// Daftar Pengumuman Kelas Terbaru (styling bersih identik `AnnouncementItem.jsx`).
class HomeRecentAnnouncementsSection extends StatelessWidget {
  final List<HomeAnnouncementItem> announcements;
  final ValueChanged<HomeAnnouncementItem>? onAnnouncementTap;

  const HomeRecentAnnouncementsSection({
    super.key,
    required this.announcements,
    this.onAnnouncementTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Pengumuman Terbaru',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        ...announcements.map((HomeAnnouncementItem ann) {
          final String initial = ann.teacherName.trim().isNotEmpty
              ? ann.teacherName.trim()[0].toUpperCase()
              : 'G';

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.all(15),
              onTap: onAnnouncementTap != null
                  ? () => onAnnouncementTap!(ann)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.14),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.28),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              ann.teacherName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${ann.subjectName} • ${ann.dateLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: bodyColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    ann.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: bodyColor,
                      height: 1.45,
                    ),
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
