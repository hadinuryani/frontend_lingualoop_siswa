import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../models/class_models.dart';

/// Tab Kehadiran per pertemuan dalam satu kelas beserta tombol Scan QR.
class ClassAttendanceTab extends StatelessWidget {
  final List<ClassMeetingAttendanceItem> meetings;
  final VoidCallback onScanQrTap;
  final VoidCallback? onLeaveRequestTap;

  const ClassAttendanceTab({
    super.key,
    required this.meetings,
    required this.onScanQrTap,
    this.onLeaveRequestTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final int total = meetings.length;
    final int hadir = meetings
        .where((ClassMeetingAttendanceItem m) => m.status == 'H')
        .length;
    final int izinSakit = meetings
        .where((ClassMeetingAttendanceItem m) =>
            m.status == 'I' || m.status == 'S')
        .length;
    final int alpha = meetings
        .where((ClassMeetingAttendanceItem m) => m.status == 'A')
        .length;
    final int pct = total > 0 ? ((hadir / total) * 100).round() : 100;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Persentase Kehadiran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: bodyColor,
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryStrong,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Hadir: $hadir  •  Izin/Sakit: $izinSakit  •  Alpha: $alpha',
                style: TextStyle(fontSize: 12, color: titleColor),
              ),
              const SizedBox(height: 14),
              AppButton(
                label: 'Scan QR Kehadiran',
                icon: Icons.qr_code_scanner_rounded,
                onPressed: onScanQrTap,
              ),
              if (onLeaveRequestTap != null) ...<Widget>[
                const SizedBox(height: 8),
                AppButton(
                  label: 'Ajukan Izin / Sakit',
                  icon: Icons.edit_calendar_outlined,
                  isOutlined: true,
                  onPressed: onLeaveRequestTap,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Riwayat Kehadiran Kelas',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 10),
        if (meetings.isEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Center(
              child: Text(
                'Belum ada catatan pertemuan kelas.',
                style: TextStyle(fontSize: 13, color: bodyColor),
              ),
            ),
          )
        else
          ...meetings.map((ClassMeetingAttendanceItem m) {
            final (String label, Color color) = _statusMeta(m.status, bodyColor);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurfaceMuted,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'P${m.meetingNumber}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            m.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${m.dateText} • ${m.timeText}',
                            style: TextStyle(fontSize: 11, color: bodyColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color,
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

  (String, Color) _statusMeta(String status, Color neutralColor) {
    switch (status.toUpperCase()) {
      case 'H':
        return ('Hadir', AppColors.primaryStrong);
      case 'A':
        return ('Alpha', AppColors.danger);
      case 'S':
        return ('Sakit', neutralColor);
      case 'I':
        return ('Izin', neutralColor);
      default:
        return (status, neutralColor);
    }
  }
}
