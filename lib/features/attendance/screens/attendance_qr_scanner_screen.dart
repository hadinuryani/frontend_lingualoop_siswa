import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/attendance_service.dart';
import '../../../widgets/app_button.dart';
import '../../classes/models/class_models.dart';

/// Halaman Kamera Scan QR Absensi Siswa menggunakan kamera perangkat (`mobile_scanner`)
/// dan validasi lokasi GPS (`geolocator`) sebelum mengirim ke `POST /attendance/scan`.
class AttendanceQrScannerScreen extends StatefulWidget {
  const AttendanceQrScannerScreen({super.key});

  @override
  State<AttendanceQrScannerScreen> createState() =>
      _AttendanceQrScannerScreenState();
}

class _AttendanceQrScannerScreenState extends State<AttendanceQrScannerScreen> {
  final AttendanceService _attendanceService = AttendanceService();
  final MobileScannerController _scannerController = MobileScannerController(
    formats: const <BarcodeFormat>[BarcodeFormat.qrCode],
  );

  bool _flashEnabled = false;
  bool _isProcessing = false;
  String _statusText = 'Arahkan kamera ke QR Code absensi guru';

  static const StudentClassItem _scannedBioClass = StudentClassItem(
    id: 'cls-bio-xi-ipa-1',
    subjectName: 'Biologi',
    subjectCode: 'BIO-11',
    teacherName: 'Guru LinguaLoop',
    major: 'XI IPA 1',
    scheduleDay: 'Senin',
    scheduleTime: '07:00 - 08:30 WIB',
    room: 'Lab Biologi',
    pendingTasksCount: 1,
    accentColor: AppColors.primary,
    icon: Icons.biotech_rounded,
  );

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    String? rawToken;
    for (final Barcode barcode in capture.barcodes) {
      final String candidate = (barcode.rawValue ?? '').trim();
      if (candidate.isNotEmpty) {
        rawToken = candidate;
        break;
      }
    }
    if (rawToken == null || rawToken.isEmpty) return;

    await _processQrToken(rawToken);
  }

  Future<void> _processQrToken(String qrToken) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _statusText = 'Mengambil lokasi GPS & memvalidasi QR...';
    });

    try {
      await _scannerController.stop();
    } catch (_) {
      // Abaikan bila kamera belum aktif di environment test.
    }

    try {
      if (!ApiClient.instance.isAuthenticated) {
        await _handlePreviewValidScan();
        return;
      }

      final Position? position = await _acquirePosition();
      if (position == null) {
        await _resumeScanner();
        return;
      }

      if (mounted) {
        setState(() => _statusText = 'Mengirim absensi ke server...');
      }

      final ScanQrResultData res = await _attendanceService.scanQr(
        qrToken: qrToken,
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Absensi ${res.subjectName} Pertemuan ${res.meetingNumber} tercatat hadir!',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.classDetail,
        arguments: ClassDetailRouteArgs(
          initialTabIndex: 3, // Tab Absen
          classItem: StudentClassItem(
            id: res.subjectClassId.isNotEmpty
                ? res.subjectClassId
                : res.subjectId,
            classId: res.classId,
            subjectId: res.subjectId,
            subjectName: res.subjectName,
            subjectCode: '',
            teacherName: res.teacherName,
            major: '',
            scheduleDay: res.scheduleDay.isNotEmpty ? res.scheduleDay : '-',
            scheduleTime:
                res.scheduleTime.isNotEmpty ? res.scheduleTime : '-',
            room: res.room.isNotEmpty ? res.room : '-',
            accentColor: AppColors.primary,
            icon: Icons.fact_check_rounded,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      final String msgLower = e.message.toLowerCase();
      if (msgLower.contains('radius') ||
          msgLower.contains('lokasi') ||
          msgLower.contains('jarak')) {
        await _showOutOfRangeDialog(detail: e.message);
      } else {
        await _showClassNotFoundDialog(detail: e.message);
      }
      await _resumeScanner();
    } catch (_) {
      if (!mounted) return;
      await _showClassNotFoundDialog(
        detail: 'Gagal memproses QR Code. Periksa koneksi internet dan coba lagi.',
      );
      await _resumeScanner();
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusText = 'Arahkan kamera ke QR Code absensi guru';
        });
      }
    }
  }

  Future<void> _resumeScanner() async {
    try {
      await _scannerController.start();
    } catch (_) {
      // Abaikan bila kamera tidak tersedia.
    }
  }

  Future<Position?> _acquirePosition() async {
    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return null;
        await _showLocationActionDialog(
          title: 'GPS Belum Aktif',
          message:
              'Aktifkan layanan lokasi (GPS) di HP Anda terlebih dahulu untuk memvalidasi kehadiran di ruang kelas.',
          actionLabel: 'Buka Pengaturan GPS',
          onAction: Geolocator.openLocationSettings,
        );
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        if (!mounted) return null;
        await _showLocationActionDialog(
          title: 'Izin Lokasi Ditolak',
          message:
              'Aplikasi memerlukan izin lokasi agar sistem dapat memverifikasi Anda berada di dalam kelas.',
          actionLabel: 'Tutup',
          onAction: null,
        );
        return null;
      }
      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return null;
        await _showLocationActionDialog(
          title: 'Izin Lokasi Diblokir',
          message:
              'Izin lokasi diblokir permanen. Silakan aktifkan izin lokasi melalui pengaturan aplikasi.',
          actionLabel: 'Buka Pengaturan',
          onAction: Geolocator.openAppSettings,
        );
        return null;
      }

      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
    } on TimeoutException {
      if (!mounted) return null;
      await _showLocationActionDialog(
        title: 'Sinyal GPS Lemah',
        message:
            'Gagal memperoleh koordinat lokasi tepat waktu. Pastikan GPS aktif lalu coba scan ulang.',
        actionLabel: 'Tutup',
        onAction: () async {},
      );
      return null;
    } catch (_) {
      if (!mounted) return null;
      await _showLocationActionDialog(
        title: 'Lokasi Tidak Tersedia',
        message:
            'Tidak dapat membaca lokasi perangkat saat ini. Pastikan GPS dan izin lokasi aktif.',
        actionLabel: 'Tutup',
        onAction: () async {},
      );
      return null;
    }
  }

  Future<void> _handlePreviewValidScan() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Absensi Biologi (XI IPA 1) berhasil dicatat!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.classDetail,
      arguments: const ClassDetailRouteArgs(
        classItem: _scannedBioClass,
        initialTabIndex: 3, // Tab Absen
      ),
    );
  }

  Future<void> _toggleFlash() async {
    try {
      await _scannerController.toggleTorch();
      if (!mounted) return;
      setState(() => _flashEnabled = !_flashEnabled);
    } catch (_) {
      // Abaikan bila perangkat tidak mendukung flash.
    }
  }

  Future<void> _openManualTokenDialog() async {
    final TextEditingController controller = TextEditingController();
    final String? token = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Masukkan Kode Sesi QR',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Contoh: LLP-XXXX',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Kirim Absen'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (token != null && token.isNotEmpty && mounted) {
      await _processQrToken(token);
    }
  }

  Future<void> _showLocationActionDialog({
    required String title,
    required String message,
    required String actionLabel,
    required Future<void> Function()? onAction,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            message,
            style: const TextStyle(fontSize: 13, height: 1.45),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
            if (onAction != null && actionLabel != 'Tutup')
              FilledButton(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  await onAction();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(actionLabel),
              ),
          ],
        );
      },
    );
  }

  Future<void> _showOutOfRangeDialog({String? detail}) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off_rounded,
              color: AppColors.danger,
              size: 28,
            ),
          ),
          title: const Text(
            'Lokasi di Luar Jangkauan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            detail ??
                'Posisi kamu terdeteksi berada di luar jangkauan ruang kelas. Pastikan kamu berada di dalam kelas dan layanan GPS aktif sebelum memindai ulang.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.45),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: 'Coba Scan Lagi',
                icon: Icons.qr_code_scanner_rounded,
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showClassNotFoundDialog({String? detail}) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: AppColors.danger,
              size: 28,
            ),
          ),
          title: const Text(
            'Kelas Tidak Ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Text(
            detail ??
                'QR Code tidak valid atau sesi absensi sudah dinonaktifkan oleh guru. Minta guru untuk membuka kembali absensi pertemuan.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.45),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            SizedBox(
              width: double.infinity,
              child: AppButton(
                label: 'Scan Ulang QR',
                icon: Icons.refresh_rounded,
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color sheetBg = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final bool isAuth = ApiClient.instance.isAuthenticated;

    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Kamera Live Full-Screen Edge-to-Edge
          Positioned.fill(
            child: MobileScanner(
              controller: _scannerController,
              fit: BoxFit.cover,
              onDetect: _onDetect,
              errorBuilder: (
                BuildContext context,
                MobileScannerException error,
              ) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.videocam_off_rounded,
                          size: 48,
                          color: Colors.white54,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          error.errorDetails?.message ??
                              'Kamera tidak dapat diakses. Pastikan izin kamera diaktifkan.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: Geolocator.openAppSettings,
                          child: const Text('Buka Pengaturan Izin'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Overlay Top Bar + Frame Scanner + Bottom Panel
          Column(
            children: <Widget>[
              // Top Bar Kamera dengan gradient tipis agar teks selalu terbaca
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Colors.black.withValues(alpha: 0.65),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: Row(
                      children: <Widget>[
                        IconButton.filled(
                          onPressed: () => Navigator.pop(context),
                          style: IconButton.styleFrom(
                            backgroundColor:
                                Colors.black.withValues(alpha: 0.42),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.close_rounded, size: 22),
                          tooltip: 'Tutup Kamera',
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Scan QR Absensi',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Arahkan kamera ke layar Smart TV kelas',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFE4E4E7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filled(
                          onPressed: _toggleFlash,
                          style: IconButton.styleFrom(
                            backgroundColor: _flashEnabled
                                ? AppColors.primary
                                : Colors.black.withValues(alpha: 0.42),
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(
                            _flashEnabled
                                ? Icons.flash_on_rounded
                                : Icons.flash_off_rounded,
                            size: 20,
                          ),
                          tooltip: 'Lampu Flash',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Frame Scanner di tengah area kamera
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SizedBox(
                        width: 248,
                        height: 248,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            Container(
                              width: 248,
                              height: 248,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                            ),
                            Positioned(
                              left: 20,
                              right: 20,
                              child: Container(
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(999),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.6),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _buildCorner(top: true, left: true),
                            _buildCorner(top: true, left: false),
                            _buildCorner(top: false, left: true),
                            _buildCorner(top: false, left: false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _statusText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Panel
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: sheetBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(top: BorderSide(color: borderColor)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (!isAuth) ...<Widget>[
                          Text(
                            'Uji Simulasi Scan (Mode Preview)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: mutedColor,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _buildSimButton(
                                  label: 'QR Valid',
                                  icon: Icons.check_circle_outline_rounded,
                                  color: AppColors.primary,
                                  isDark: isDark,
                                  onTap: _handlePreviewValidScan,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildSimButton(
                                  label: 'Luar Lokasi',
                                  icon: Icons.location_off_outlined,
                                  color: AppColors.danger,
                                  isDark: isDark,
                                  onTap: _showOutOfRangeDialog,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildSimButton(
                                  label: 'QR Nonaktif',
                                  icon: Icons.error_outline_rounded,
                                  color: titleColor,
                                  isDark: isDark,
                                  onTap: _showClassNotFoundDialog,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ] else ...<Widget>[
                          AppButton(
                            label: 'Masukkan Kode QR Manual',
                            icon: Icons.keyboard_outlined,
                            onPressed:
                                _isProcessing ? null : _openManualTokenDialog,
                          ),
                          const SizedBox(height: 10),
                        ],
                        AppButton(
                          label: 'Lihat Riwayat & Ajukan Izin',
                          icon: Icons.history_rounded,
                          isOutlined: true,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    const double size = 28;
    const BorderSide side = BorderSide(color: AppColors.primary, width: 4);

    return Positioned(
      top: top ? 0 : null,
      bottom: top ? null : 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: top && left ? const Radius.circular(20) : Radius.zero,
            topRight: top && !left ? const Radius.circular(20) : Radius.zero,
            bottomLeft: !top && left ? const Radius.circular(20) : Radius.zero,
            bottomRight:
                !top && !left ? const Radius.circular(20) : Radius.zero,
          ),
          border: Border(
            top: top ? side : BorderSide.none,
            bottom: top ? BorderSide.none : side,
            left: left ? side : BorderSide.none,
            right: left ? BorderSide.none : side,
          ),
        ),
      ),
    );
  }

  Widget _buildSimButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: <Widget>[
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
