import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../services/attendance_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_button.dart';
import '../models/attendance_models.dart';

/// Bottom sheet modal pengajuan Izin / Sakit terhubung ke `POST /attendance/leave-requests`.
Future<AttendanceLeaveItem?> showLeaveRequestBottomSheet(
  BuildContext context, {
  required AttendanceService attendanceService,
}) async {
  final ImagePicker imagePicker = ImagePicker();
  final StudentPortalService portalService = StudentPortalService();
  String selectedType = 'I';
  final TextEditingController reasonController = TextEditingController();
  DateTimeRange selectedRange = DateTimeRange(
    start: AppSessionStore.instance.serverNow,
    end: AppSessionStore.instance.serverNow,
  );
  String? attachmentName;
  String? attachmentUrl;
  bool isUploadingAttachment = false;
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
          final String startIso = AppHelpers.toIsoDate(selectedRange.start);
          final String endIso = AppHelpers.toIsoDate(selectedRange.end);
          final String rangeLabel = startIso == endIso
              ? startIso
              : '$startIso s/d $endIso';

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
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pengajuan akan diteruskan ke wali kelas dan guru mapel.',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      _TypeOptionChip(
                        label: 'Izin',
                        selected: selectedType == 'I',
                        onTap: () => setSheetState(() => selectedType = 'I'),
                      ),
                      const SizedBox(width: 10),
                      _TypeOptionChip(
                        label: 'Sakit',
                        selected: selectedType == 'S',
                        onTap: () => setSheetState(() => selectedType = 'S'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final DateTime baseNow =
                          AppSessionStore.instance.serverNow;
                      final DateTimeRange? picked = await showDateRangePicker(
                        context: sheetContext,
                        firstDate: baseNow.subtract(const Duration(days: 30)),
                        lastDate: baseNow.add(const Duration(days: 60)),
                        initialDateRange: selectedRange,
                      );
                      if (picked != null && sheetContext.mounted) {
                        setSheetState(() => selectedRange = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.date_range_rounded,
                            size: 18,
                            color: AppColors.primaryStrong,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tanggal: $rangeLabel',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                          ),
                          Text(
                            'Ubah',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reasonController,
                    maxLines: 3,
                    style: TextStyle(fontSize: 13, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Tuliskan alasan izin atau sakit...',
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
                    onTap: isUploadingAttachment
                        ? null
                        : () async {
                            if (attachmentName != null) {
                              setSheetState(() {
                                attachmentName = null;
                                attachmentUrl = null;
                              });
                              return;
                            }
                            final XFile? picked = await imagePicker.pickImage(
                              source: ImageSource.gallery,
                              imageQuality: 85,
                              maxWidth: 1600,
                            );
                            if (picked == null || !sheetContext.mounted) return;
                            if (!ApiClient.instance.isAuthenticated) {
                              setSheetState(() => attachmentName = picked.name);
                              return;
                            }
                            setSheetState(() => isUploadingAttachment = true);
                            try {
                              final Map<String, String> up =
                                  await portalService.uploadFile(
                                filePath: picked.path,
                                resourceType: 'leave_requests',
                              );
                              if (!sheetContext.mounted) return;
                              setSheetState(() {
                                attachmentUrl = up['url'];
                                attachmentName = (up['name']?.isNotEmpty ?? false)
                                    ? up['name']
                                    : picked.name;
                              });
                            } on ApiException catch (e) {
                              if (!sheetContext.mounted) return;
                              ScaffoldMessenger.of(sheetContext).showSnackBar(
                                SnackBar(
                                  content: Text(e.message),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } finally {
                              if (sheetContext.mounted) {
                                setSheetState(
                                    () => isUploadingAttachment = false);
                              }
                            }
                          },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: fillColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: attachmentName != null
                              ? AppColors.primary
                              : borderColor,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            attachmentName != null
                                ? Icons.check_circle_rounded
                                : Icons.attach_file_rounded,
                            size: 18,
                            color: attachmentName != null
                                ? AppColors.primaryStrong
                                : mutedColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isUploadingAttachment
                                  ? 'Mengunggah foto surat...'
                                  : (attachmentName != null
                                      ? '$attachmentName terlampir (Ketuk untuk hapus)'
                                      : 'Lampirkan Foto Surat Dokter / Izin (Opsional)'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                    onPressed: (isSubmitting || isUploadingAttachment)
                        ? null
                        : () async {
                            final String reason = reasonController.text.trim();
                            if (reason.isEmpty) return;

                            if (ApiClient.instance.isAuthenticated) {
                              setSheetState(() => isSubmitting = true);
                              try {
                                final AttendanceLeaveItem created =
                                    await attendanceService.createLeaveRequest(
                                  leaveType: selectedType,
                                  startDate: startIso,
                                  endDate: endIso,
                                  reason: reason,
                                  attachmentUrl: attachmentUrl ?? '',
                                  attachmentName: attachmentName ?? '',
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
                                  subjectName: 'Izin Kelas',
                                  type: selectedType,
                                  dateText: rangeLabel,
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

class _TypeOptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeOptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : borderColor,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.primaryStrong : titleColor,
            ),
          ),
        ),
      ),
    );
  }
}
