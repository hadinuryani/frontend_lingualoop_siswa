import 'dart:io';

import 'package:material_ui/material_ui.dart';
import '../core/constants/api_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/helpers.dart';

/// Avatar lingkaran terpadu dengan dukungan foto lokal/remote dan fallback huruf inisial.
class UserAvatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final String? localFilePath;
  final double size;
  final double? fontSize;
  final Color? backgroundColor;
  final Color? textColor;
  final BoxBorder? border;
  final String initialFallback;

  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.localFilePath,
    this.size = 40,
    this.fontSize,
    this.backgroundColor,
    this.textColor,
    this.border,
    this.initialFallback = 'S',
  });

  @override
  Widget build(BuildContext context) {
    final String initial =
        AppHelpers.initialFromName(name, fallback: initialFallback);
    final Widget fallback = Text(
      initial,
      style: TextStyle(
        fontSize: fontSize ?? size * 0.35,
        fontWeight: FontWeight.w800,
        color: textColor ?? AppColors.primaryStrong,
      ),
    );

    Widget content = fallback;
    final String? local = localFilePath?.trim();
    if (local != null && local.isNotEmpty) {
      content = ClipOval(
        child: Image.file(
          File(local),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Center(child: fallback),
        ),
      );
    } else {
      final String? resolvedUrl =
          AppHelpers.resolveMediaUrl(photoUrl, ApiConstants.baseUrl);
      if (resolvedUrl != null) {
        content = ClipOval(
          child: Image.network(
            resolvedUrl,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Center(child: fallback),
          ),
        );
      }
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ?? AppColors.primary.withValues(alpha: 0.14),
        border: border,
      ),
      child: content,
    );
  }
}
