import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../models/class_models.dart';

/// Daftar chip lampiran file/tautan untuk pengumuman dan materi kelas.
class ClassAttachmentWrap extends StatelessWidget {
  final List<ClassAttachment> attachments;
  final ValueChanged<ClassAttachment> onTapAttachment;

  const ClassAttachmentWrap({
    super.key,
    required this.attachments,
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

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: attachments.map((ClassAttachment att) {
        final IconData icon = _iconForType(att.type);
        return InkWell(
          onTap: () => onTapAttachment(att),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface
                  : AppColors.lightSurfaceMuted,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 15, color: AppColors.primaryStrong),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 190),
                  child: Text(
                    att.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                ),
                if (att.sizeOrUrl.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 6),
                  Text(
                    att.sizeOrUrl,
                    style: TextStyle(fontSize: 11, color: mutedColor),
                  ),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'link':
        return Icons.link_rounded;
      case 'image':
        return Icons.image_outlined;
      case 'ppt':
        return Icons.slideshow_outlined;
      default:
        return Icons.description_outlined;
    }
  }
}
