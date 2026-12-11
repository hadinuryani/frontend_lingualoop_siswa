import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../services/attendance_service.dart';
import '../../../widgets/app_button.dart';
import '../models/attendance_models.dart';

/// Bottom sheet modal pengajuan Izin / Sakit terhubung ke `POST /attendance/leave-requests`.
Future<AttendanceLeaveItem?> showLeaveRequestBottomSheet(
  BuildContext context, {
  required AttendanceService attendanceService,
}) async {
  String selectedType = 'I';
  final TextEditingController reasonController = TextEditingController();
  bool hasAttachment = false;
  bool isSubmitting = false;

  final AttendanceLeaveItem? result =
      await showModalBottomSheet<AttendanceLeaveItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final bool isDark = Theme.of(sheetContext).brightness == Brightness.dark;
      final Color sheetBg = isDark ? AppColors.darkCard : AppColors.lightBg;
      final Color titleColor =
          isDark ? AppColors.darkText : const Color(0xFF1E293B);
      final Color mutedColor =
          isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
      final Color borderColor =
          isDark ? AppColors.darkBorder : AppColors.lightBorder;
      final Color fillColor =
          isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted;

      return StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ajukan Izin / Sakit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pengajuan akan diteruskan ke guru pengampu atau wali kelas.',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _ChoicePill(
                          label: 'Izin',
                          isActive: selectedType == 'I',
                          borderColor: borderColor,
                          titleColor: titleColor,
                          onTap: () => setSheetState(() => selectedType = 'I'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ChoicePill(
                          label: 'Sakit',
                          isActive: selectedType == 'S',
                          borderColor: borderColor,
                          titleColor: titleColor,
                          onTap: () => setSheetState(() => selectedType = 'S'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reasonController,
                    maxLines: 3,
                    style: TextStyle(fontSize: 13, color: titleColor),
                    decoration: InputDecoration(
                      hintText:
                          'Tuliskan alasan singkat (contoh: demam, acara keluarga)...',
                      hintStyle: TextStyle(fontSize: 12, color: mutedColor),
                      filled: true,
                      fillColor: fillColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () =>
                        setSheetState(() => hasAttachment = !hasAttachment),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              hasAttachment ? AppColors.primary : borderColor,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            hasAttachment
                                ? Icons.check_circle_rounded
                                : Icons.attach_file_rounded,
                            size: 18,
                            color: hasAttachment
                                ? AppColors.primaryStrong
                                : mutedColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasAttachment
                                  ? 'Surat_Keterangan.pdf terlampir'
                                  : 'Lampirkan Surat Dokter / Izin (Opsional)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    label: 'Kirim Pengajuan',
                    icon: Icons.send_rounded,
                    isLoading: isSubmitting,
                    onPressed: () async {
                      final String reason = reasonController.text.trim();
                      if (reason.isEmpty) return;

                      if (ApiClient.instance.isAuthenticated) {
                        setSheetState(() => isSubmitting = true);
                        try {
                          final String isoDate =
                              AppHelpers.toIsoDate(DateTime.now());
                          final AttendanceLeaveItem created =
                              await attendanceService.createLeaveRequest(
                            leaveType: selectedType,
                            startDate: isoDate,
                            endDate: isoDate,
                            reason: reason,
                            attachmentName: hasAttachment
                                ? 'Surat_Keterangan.pdf'
                                : '',
                          );
                          if (!sheetContext.mounted) return;
                          Navigator.pop(sheetContext, created);
                        } on ApiException catch (e) {
                          setSheetState(() => isSubmitting = false);
                          if (!sheetContext.mounted) return;
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(
                              content: Text(e.message),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      } else {
                        Navigator.pop(
                          sheetContext,
                          AttendanceLeaveItem(
                            id: 'lv-${DateTime.now().millisecondsSinceEpoch}',
                            subjectName: 'Semua Mapel Kelas',
                            type: selectedType,
                            dateText: 'Hari ini',
                            reason: reason,
                            approvalStatus: 'Menunggu',
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  reasonController.dispose();
  return result;
}

class _ChoicePill extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color borderColor;
  final Color titleColor;
  final VoidCallback onTap;

  const _ChoicePill({
    required this.label,
    required this.isActive,
    required this.borderColor,
    required this.titleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive ? AppColors.primary : borderColor,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : titleColor,
          ),
        ),
      ),
    );
  }
}
