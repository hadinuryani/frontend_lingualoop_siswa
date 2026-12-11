import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/attendance_service.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../data/attendance_preview_data.dart';
import '../models/attendance_models.dart';
import '../widgets/leave_request_bottom_sheet.dart';

/// Fitur 6: Halaman Riwayat Kehadiran, Pengajuan Izin/Sakit, dan Peluncur Scan QR.
class AttendanceScreen extends StatefulWidget {
  final bool showAppBar;

  const AttendanceScreen({super.key, this.showAppBar = true});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  bool _isLoading = false;
  String? _errorMessage;

  late final List<AttendanceRecordItem> _records =
      List<AttendanceRecordItem>.of(AttendancePreviewData.records);
  late final List<AttendanceLeaveItem> _leaveRequests =
      List<AttendanceLeaveItem>.of(AttendancePreviewData.leaveRequests);

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _records.clear();
      _leaveRequests.clear();
      _loadAttendance();
    }
  }

  Future<void> _loadAttendance() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final StudentAttendanceData data =
          await _attendanceService.fetchMyAttendance();
      if (!mounted) return;
      setState(() {
        _records
          ..clear()
          ..addAll(data.records);
        _leaveRequests
          ..clear()
          ..addAll(data.leaveRequests);
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat riwayat absensi.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openLeaveModal() async {
    final AttendanceLeaveItem? created = await showLeaveRequestBottomSheet(
      context,
      attendanceService: _attendanceService,
    );
    if (created == null || !mounted) return;

    setState(() => _leaveRequests.insert(0, created));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengajuan izin berhasil dikirim.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor =
        isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final int hadirCount =
        _records.where((AttendanceRecordItem r) => r.status == 'H').length;
    final int izinSakitCount = _records
        .where((AttendanceRecordItem r) => r.status == 'I' || r.status == 'S')
        .length;
    final int alphaCount =
        _records.where((AttendanceRecordItem r) => r.status == 'A').length;
    final int presentRate = _records.isEmpty
        ? 0
        : ((hadirCount / _records.length) * 100).round();

    final Widget content = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadAttendance,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          widget.showAppBar ? 28 : 104,
        ),
        children: <Widget>[
          if (_isLoading) ...<Widget>[
            const LinearProgressIndicator(
              minHeight: 2.5,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
          ],
          if (_errorMessage != null) ...<Widget>[
            AppErrorBanner(
              message: _errorMessage!,
              onRetry: _loadAttendance,
            ),
            const SizedBox(height: 12),
          ],

          // Kartu Ringkasan & Aksi Utama Scan QR
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Kehadiran Semester',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$presentRate%',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        _buildMiniStat(
                          label: 'Hadir',
                          value: '$hadirCount',
                          color: AppColors.primaryStrong,
                          mutedColor: mutedColor,
                        ),
                        const SizedBox(width: 14),
                        _buildMiniStat(
                          label: 'Izin/Sakit',
                          value: '$izinSakitCount',
                          color: titleColor,
                          mutedColor: mutedColor,
                        ),
                        const SizedBox(width: 14),
                        _buildMiniStat(
                          label: 'Alpha',
                          value: '$alphaCount',
                          color: AppColors.danger,
                          mutedColor: mutedColor,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Scan QR Absensi',
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.attendanceScanner,
                  ),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Ajukan Izin / Sakit',
                  icon: Icons.edit_calendar_outlined,
                  isOutlined: true,
                  onPressed: _openLeaveModal,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          if (_leaveRequests.isNotEmpty) ...<Widget>[
            Text(
              'Pengajuan Izin & Sakit',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 10),
            ..._leaveRequests.map((AttendanceLeaveItem lv) {
              final bool approved = lv.approvalStatus == 'Disetujui';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${lv.type == 'S' ? 'Sakit' : 'Izin'} • ${lv.subjectName}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${lv.dateText} • ${lv.reason}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        lv.approvalStatus,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color:
                              approved ? AppColors.primaryStrong : mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],

          Text(
            'Riwayat Kehadiran',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 10),

          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List<Widget>.generate(_records.length, (int idx) {
                final AttendanceRecordItem item = _records[idx];
                final String statusLabel;
                final Color statusColor;
                switch (item.status) {
                  case 'H':
                    statusLabel = 'Hadir';
                    statusColor = AppColors.primaryStrong;
                    break;
                  case 'I':
                    statusLabel = 'Izin';
                    statusColor = titleColor;
                    break;
                  case 'S':
                    statusLabel = 'Sakit';
                    statusColor = titleColor;
                    break;
                  default:
                    statusLabel = 'Alpha';
                    statusColor = AppColors.danger;
                    break;
                }

                return Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${item.subjectName} • P${item.meetingNumber}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.meetingTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: mutedColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.timeText == '-'
                                      ? item.dateText
                                      : '${item.dateText} • ${item.timeText}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (idx < _records.length - 1)
                      Divider(height: 1, color: borderColor),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );

    if (!widget.showAppBar) {
      return Container(color: canvasColor, child: content);
    }

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Absensi & Izin',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
      ),
      body: content,
    );
  }

  Widget _buildMiniStat({
    required String label,
    required String value,
    required Color color,
    required Color mutedColor,
  }) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: mutedColor,
          ),
        ),
      ],
    );
  }
}
