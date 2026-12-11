import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';
import '../models/class_models.dart';
import 'class_attachment_wrap.dart';

/// Tab Pengumuman kelas lengkap dengan lampiran, polling interaktif, dan komentar.
class ClassAnnouncementsTab extends StatelessWidget {
  final List<ClassAnnouncementItem> announcements;
  final void Function(ClassAnnouncementItem item, String optionId) onVotePoll;
  final Future<void> Function(ClassAnnouncementItem item, String content)
      onAddComment;
  final ValueChanged<ClassAttachment> onTapAttachment;

  const ClassAnnouncementsTab({
    super.key,
    required this.announcements,
    required this.onVotePoll,
    required this.onAddComment,
    required this.onTapAttachment,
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

    if (announcements.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Center(
            child: Text(
              'Belum ada pengumuman di kelas ini.',
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: announcements.length,
      itemBuilder: (BuildContext context, int index) {
        final ClassAnnouncementItem item = announcements[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.campaign_outlined,
                        size: 18,
                        color: AppColors.primaryStrong,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            item.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          Text(
                            item.date,
                            style: TextStyle(fontSize: 11, color: mutedColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  item.content,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: titleColor.withValues(alpha: 0.92),
                  ),
                ),
                if (item.attachments.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 12),
                  ClassAttachmentWrap(
                    attachments: item.attachments,
                    onTapAttachment: onTapAttachment,
                  ),
                ],
                if (item.pollQuestion != null &&
                    item.pollOptions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  _AnnouncementPollBox(
                    item: item,
                    isDark: isDark,
                    titleColor: titleColor,
                    mutedColor: mutedColor,
                    borderColor: borderColor,
                    onVote: (String optId) => onVotePoll(item, optId),
                  ),
                ],
                const SizedBox(height: 12),
                Divider(height: 1, color: borderColor),
                const SizedBox(height: 10),
                if (item.comments.isNotEmpty) ...<Widget>[
                  ...item.comments.map((ClassCommentItem c) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${c.authorName} • ${c.date}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.content,
                            style: TextStyle(
                              fontSize: 12,
                              color: titleColor.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openCommentSheet(context, item),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryStrong,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 15),
                    label: Text(
                      item.comments.isEmpty
                          ? 'Tulis Komentar'
                          : 'Komentar (${item.comments.length})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openCommentSheet(BuildContext context, ClassAnnouncementItem item) {
    final TextEditingController controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        final EdgeInsets insets = MediaQuery.of(sheetContext).viewInsets;
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, insets.bottom + 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Komentar untuk ${item.authorName}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Tulis tanggapan atau pertanyaanmu...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () {
                    final String text = controller.text.trim();
                    if (text.isEmpty) return;
                    Navigator.pop(sheetContext);
                    onAddComment(item, text);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Kirim Komentar'),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }
}

class _AnnouncementPollBox extends StatelessWidget {
  final ClassAnnouncementItem item;
  final bool isDark;
  final Color titleColor;
  final Color mutedColor;
  final Color borderColor;
  final ValueChanged<String> onVote;

  const _AnnouncementPollBox({
    required this.item,
    required this.isDark,
    required this.titleColor,
    required this.mutedColor,
    required this.borderColor,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    final int totalVotes = item.pollOptions.fold<int>(
      0,
      (int sum, ClassPollOption o) => sum + o.votes,
    );
    final bool hasVoted = item.userVotedOptionId != null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            item.pollQuestion!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 8),
          ...item.pollOptions.map((ClassPollOption opt) {
            final bool isSelected = item.userVotedOptionId == opt.id;
            final int pct =
                totalVotes > 0 ? ((opt.votes / totalVotes) * 100).round() : 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () => onVote(opt.id),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : (isDark ? AppColors.darkCard : Colors.white),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : borderColor,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        size: 16,
                        color: isSelected ? AppColors.primaryStrong : mutedColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          opt.text,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: titleColor,
                          ),
                        ),
                      ),
                      if (hasVoted)
                        Text(
                          '$pct%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.primaryStrong
                                : mutedColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
