import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';
import '../models/class_models.dart';
import 'class_attachment_wrap.dart';

/// Tab Materi kelas yang dikelompokkan per topik pembelajaran.
class ClassMaterialsTab extends StatelessWidget {
  final List<ClassMaterialItem> materials;
  final ValueChanged<ClassAttachment> onTapAttachment;

  const ClassMaterialsTab({
    super.key,
    required this.materials,
    required this.onTapAttachment,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    if (materials.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: AppCard(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Center(
            child: Text(
              'Belum ada materi pembelajaran diunggah.',
              style: TextStyle(fontSize: 13, color: mutedColor),
            ),
          ),
        ),
      );
    }

    final Map<String, List<ClassMaterialItem>> grouped =
        <String, List<ClassMaterialItem>>{};
    for (final ClassMaterialItem item in materials) {
      grouped.putIfAbsent(item.topic, () => <ClassMaterialItem>[]).add(item);
    }

    final List<MapEntry<String, List<ClassMaterialItem>>> entries =
        grouped.entries.toList();

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: entries.length,
      itemBuilder: (BuildContext context, int index) {
        final MapEntry<String, List<ClassMaterialItem>> entry = entries[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                entry.key,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryStrong,
                ),
              ),
              const SizedBox(height: 8),
              ...entry.value.map((ClassMaterialItem mat) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          mat.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${mat.authorName} • ${mat.date}',
                          style: TextStyle(fontSize: 11, color: mutedColor),
                        ),
                        if (mat.description.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            mat.description,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.45,
                              color: titleColor.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                        if (mat.attachments.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 12),
                          ClassAttachmentWrap(
                            attachments: mat.attachments,
                            onTapAttachment: onTapAttachment,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
