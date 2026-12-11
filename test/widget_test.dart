import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_siswa/core/theme/app_theme.dart';
import 'package:frontend_siswa/main.dart';
import 'package:frontend_siswa/routes/app_routes.dart';
import 'package:frontend_siswa/widgets/student_top_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('SplashScreen navigates to LoginScreen and validates form', (WidgetTester tester) async {
    await tester.pumpWidget(const LinguaLoopApp());

    // Verify animated SplashScreen renders LinguaLoop logo then navigates to LoginScreen
    expect(find.byType(Image), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun Siswa'), findsOneWidget);

    // Verify empty login validation
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Username atau email wajib diisi.'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
  });

  testWidgets('LinguaLoopApp renders Beranda dashboard and bottom navbar', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        initialRoute: AppRoutes.main,
        routes: AppRoutes.routes,
      ),
    );

    expect(find.textContaining('Selamat datang'), findsOneWidget);
    expect(find.text('TOTAL MAPEL'), findsOneWidget);
    expect(find.text('Jadwal Hari Ini'), findsAtLeastNWidgets(1));
    expect(find.text('Beranda'), findsAtLeastNWidgets(1));
    expect(find.text('Kelas'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Tugas & Ujian Aktif'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tugas & Ujian Aktif'), findsOneWidget);

    // Scroll slightly upward so auto-hide StudentBottomNav reappears cleanly
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();

    // Open ProfileScreen from StudentTopBar avatar
    await tester.tap(
      find.descendant(
        of: find.byType(StudentTopBar),
        matching: find.text('S'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profil Siswa'), findsOneWidget);
    expect(find.text('Profil Belum Lengkap!'), findsOneWidget);
    expect(find.text('Ganti Foto'), findsOneWidget);

    await tester.tap(find.text('Kata Sandi'));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Kata Sandi'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Open NotificationsScreen from StudentTopBar bell icon
    await tester.tap(
      find.descendant(
        of: find.byType(StudentTopBar),
        matching: find.byIcon(Icons.notifications_none_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Tandai Dibaca'), findsOneWidget);

    await tester.tap(find.text('Tandai Dibaca'));
    await tester.pumpAndSettle();
    expect(find.text('Tandai Dibaca'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Switch to Jadwal tab and verify ScheduleScreen
    await tester.tap(find.text('Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Mingguan'), findsOneWidget);
    expect(find.text('Kalender Bulanan'), findsOneWidget);

    // Switch to Nilai tab and verify GradesScreen (collapsed by default, expand on tap)
    await tester.tap(find.text('Nilai'));
    await tester.pumpAndSettle();
    expect(find.text('Rata-rata Kumulatif'), findsOneWidget);
    expect(find.text('Nilai per Mata Pelajaran'), findsOneWidget);
    expect(find.text('Rincian Penilaian (3)'), findsNothing);

    // Verify ReportCardScreen navigation from GradesScreen
    await tester.tap(find.text('Lihat Rapor'));
    await tester.pumpAndSettle();
    expect(find.text('Rapor & Catatan Wali Kelas'), findsOneWidget);
    expect(find.text('Catatan Wali Kelas'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable).last, const Offset(0, -150));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pemrograman Web & Perangkat Bergerak'));
    await tester.pumpAndSettle();
    expect(find.text('91.5'), findsOneWidget);
    expect(find.text('Rincian Penilaian (3)'), findsOneWidget);

    await tester.tap(find.text('Perlu Perhatian'));
    await tester.pumpAndSettle();
    expect(find.text('Matematika Terapan'), findsOneWidget);
    await tester.tap(find.text('Semua (5)'));
    await tester.pumpAndSettle();

    // Scroll slightly upward so auto-hide StudentBottomNav reappears
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 150));
    await tester.pumpAndSettle();

    // Tap Absensi tab -> immediately opens QR Scanner screen
    await tester.tap(find.text('Absensi'));
    await tester.pumpAndSettle();
    expect(find.text('Scan QR Absensi'), findsOneWidget);

    // Test out-of-range dialog
    await tester.tap(find.text('Luar Lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('Lokasi di Luar Jangkauan'), findsOneWidget);
    await tester.tap(find.text('Coba Scan Lagi'));
    await tester.pumpAndSettle();

    // Test invalid/inactive QR dialog
    await tester.tap(find.text('QR Nonaktif'));
    await tester.pumpAndSettle();
    expect(find.text('Kelas Tidak Ditemukan'), findsOneWidget);
    await tester.tap(find.text('Scan Ulang QR'));
    await tester.pumpAndSettle();

    // Close scanner to view AttendanceScreen (Riwayat & Izin)
    await tester.tap(find.text('Lihat Riwayat & Ajukan Izin'));
    await tester.pumpAndSettle();
    expect(find.text('Kehadiran Semester'), findsOneWidget);
    expect(find.text('Riwayat Kehadiran'), findsOneWidget);

    // Reopen scanner from AttendanceScreen and test valid scan redirect to ClassDetailScreen
    await tester.tap(find.text('Scan QR Absensi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('QR Valid'));
    await tester.pumpAndSettle();
    expect(find.text('Biologi'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Switch to Kelas tab and verify ClassesScreen -> ClassDetailScreen
    await tester.tap(find.text('Kelas'));
    await tester.pumpAndSettle();
    expect(find.text('Pemrograman Web & Perangkat Bergerak'), findsOneWidget);

    await tester.tap(find.text('Pemrograman Web & Perangkat Bergerak'));
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman'), findsOneWidget);
    expect(find.text('Materi'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Kehadiran'), findsOneWidget);

    // Switch to Kehadiran tab and verify class attendance history
    await tester.tap(find.text('Kehadiran'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Kehadiran Kelas'), findsOneWidget);
    expect(find.text('Scan QR Kehadiran'), findsOneWidget);

    // Switch to Tugas tab and open AssignmentQuizScreen
    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Kuis Pemahaman Konsep Bab 1'), findsOneWidget);

    await tester.tap(find.text('Kerjakan Sekarang').first);
    await tester.pumpAndSettle();
    expect(find.text('Soal 1'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Kumpulkan Jawaban'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Kumpulkan Jawaban'), findsOneWidget);
  });
}
