import 'dart:io';

import 'package:material_ui/material_ui.dart';
import '../core/constants/api_constants.dart';
import '../core/state/app_session_store.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/helpers.dart';

/// Top bar siswa identik dengan `StudentTopbar.jsx` di web React:
/// - Mobile (< 768dp): Logo LinguaLoop + label `LinguaLoop` / `PANEL SISWA` di kiri
/// - Tablet/Desktop (>= 768dp): Judul halaman aktif di kiri
/// - Kanan: Lonceng notifikasi, toggle mode terang/gelap, dan avatar profil siswa
class StudentTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final String studentName;
  final String username;
  final String? avatarUrl;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoutTap;
  final VoidCallback? onThemeToggle;

  const StudentTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.studentName = 'Siswa',
    this.username = 'siswa',
    this.avatarUrl,
    this.hasUnreadNotifications = false,
    this.onNotificationTap,
    this.onProfileTap,
    this.onLogoutTap,
    this.onThemeToggle,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  String get _initialLetter {
    final String trimmed = studentName.trim();
    if (trimmed.isEmpty) return 'S';
    return trimmed[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isDesktop = MediaQuery.sizeOf(context).width >= 768;
    final Color bgColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color titleColor =
        isDark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);
    final Color actionBtnBg =
        isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9);
    final Color actionIconColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final Color avatarBg = isDark
        ? const Color(0xFF042F2E).withValues(alpha: 0.85)
        : const Color(0xFFF0FDFA);
    final Color avatarTextColor =
        isDark ? const Color(0xFF5EEAD4) : const Color(0xFF115E59);

    return AppBar(
      backgroundColor: bgColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 64,
      automaticallyImplyLeading: false,
      shape: Border(bottom: BorderSide(color: borderColor, width: 1)),
      titleSpacing: 16,
      title: isDesktop
          ? Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: titleColor,
                letterSpacing: -0.3,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Image.asset(
                  'assets/images/lingualoop_icon.png',
                  height: 30,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.all_inclusive_rounded,
                    size: 28,
                    color: Color(0xFF2B8A8F),
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                          letterSpacing: -0.3,
                          color: isDark
                              ? const Color(0xFF5EEAD4)
                              : const Color(0xFF2B8A8F),
                        ),
                        children: const <TextSpan>[
                          TextSpan(text: 'Lingua'),
                          TextSpan(
                            text: 'Loop',
                            style: TextStyle(color: AppColors.secondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'PANEL SISWA',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.1,
                        height: 1.0,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
      actions: <Widget>[
        // Tombol Notifikasi (khusus mobile)
        _TopbarCircleButton(
          backgroundColor: actionBtnBg,
          onTap: onNotificationTap,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Icon(
                Icons.notifications_none_rounded,
                size: 20,
                color: actionIconColor,
              ),
              if (hasUnreadNotifications)
                Positioned(
                  top: 7,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                      border: Border.all(color: bgColor, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Toggle Mode Terang / Gelap dengan Circular Reveal (identik StudentLayout.jsx)
        Builder(
          builder: (BuildContext btnContext) {
            return _TopbarCircleButton(
              backgroundColor: actionBtnBg,
              onTap: () {
                if (onThemeToggle != null) {
                  onThemeToggle!();
                  return;
                }
                final RenderBox? box =
                    btnContext.findRenderObject() as RenderBox?;
                final Offset? center =
                    box?.localToGlobal(box.size.center(Offset.zero));
                AppSessionStore.instance.toggleDarkModeWithReveal(
                  isDark,
                  origin: center,
                );
              },
              child: Icon(
                isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                size: 19,
                color: isDark ? const Color(0xFFFBBF24) : actionIconColor,
              ),
            );
          },
        ),
        const SizedBox(width: 8),

        // Avatar Profile Dropdown (identik StudentTopbar.jsx)
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: PopupMenuButton<String>(
            tooltip: studentName,
            offset: const Offset(0, 44),
            elevation: 6,
            color: bgColor,
            surfaceTintColor: Colors.transparent,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 220, maxWidth: 240),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: borderColor),
            ),
            onSelected: (String value) {
              if (value == 'profile') {
                onProfileTap?.call();
              } else if (value == 'logout') {
                onLogoutTap?.call();
              }
            },
            itemBuilder: (BuildContext menuContext) {
              final String handle = username.trim().isEmpty
                  ? '@siswa'
                  : (username.trim().startsWith('@')
                      ? username.trim()
                      : '@${username.trim()}');
              final Color mutedColor =
                  isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

              return <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  enabled: false,
                  height: 58,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: avatarBg,
                        ),
                        alignment: Alignment.center,
                        child: _buildAvatarChild(avatarTextColor),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              studentName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            Text(
                              handle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuDivider(height: 1, color: borderColor),
                PopupMenuItem<String>(
                  value: 'profile',
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.person_outline_rounded,
                        size: 17,
                        color: actionIconColor,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Profil Saya',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuDivider(height: 1, color: borderColor),
                const PopupMenuItem<String>(
                  value: 'logout',
                  height: 42,
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.logout_rounded,
                        size: 17,
                        color: AppColors.danger,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Keluar',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ];
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: avatarBg,
              ),
              alignment: Alignment.center,
              child: _buildAvatarChild(avatarTextColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarChild(Color avatarTextColor) {
    final Widget fallback = Text(
      _initialLetter,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: avatarTextColor,
      ),
    );

    final String? raw = avatarUrl?.trim();
    if (raw == null || raw.isEmpty) return fallback;

    final String? resolved = AppHelpers.resolveMediaUrl(
      raw,
      ApiConstants.baseUrl,
    );
    if (resolved != null) {
      return ClipOval(
        child: Image.network(
          resolved,
          width: 36,
          height: 36,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    }

    return ClipOval(
      child: Image.file(
        File(raw),
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class _TopbarCircleButton extends StatelessWidget {
  final Color backgroundColor;
  final VoidCallback? onTap;
  final Widget child;

  const _TopbarCircleButton({
    required this.backgroundColor,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(child: child),
        ),
      ),
    );
  }
}
