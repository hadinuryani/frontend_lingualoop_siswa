import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/local_notification_service.dart';
import '../../../widgets/app_card.dart';

/// Kartu status pengingat deadline H-1 jam (Heads-up, Notification drawer, & Lock screen).
class DeadlineReminderBanner extends StatelessWidget {
  final LocalNotificationStatus? status;
  final VoidCallback onTestTap;
  final VoidCallback onPermissionTap;
  final VoidCallback onExactAlarmTap;

  const DeadlineReminderBanner({
    super.key,
    required this.status,
    required this.onTestTap,
    required this.onPermissionTap,
    required this.onExactAlarmTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final bool enabled = status?.notificationsEnabled ?? false;
    final bool exactAllowed = status?.exactAlarmAllowed ?? false;
    final int pendingCount = status?.pendingCount ?? 0;

    final String subtitle = enabled
        ? 'Banner melayang, laci notifikasi, & layar kunci aktif • $pendingCount jadwal H-1 jam'
        : 'Aktifkan izin notifikasi agar pengingat H-1 jam tampil saat layar terkunci.';

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                enabled
                    ? Icons.notifications_active_outlined
                    : Icons.notifications_off_outlined,
                size: 18,
                color: enabled ? AppColors.primaryStrong : mutedColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Pengingat Deadline OS (H-1 Jam)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              if (!enabled)
                TextButton(
                  onPressed: onPermissionTap,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primaryStrong,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Izinkan Notifikasi',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                )
              else if (!exactAllowed)
                TextButton(
                  onPressed: onExactAlarmTap,
                  style: TextButton.styleFrom(
                    foregroundColor: mutedColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Izin Alarm Tepat',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              TextButton.icon(
                onPressed: onTestTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryStrong,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.bolt_rounded, size: 15),
                label: const Text(
                  'Uji Banner (5 dtk)',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
