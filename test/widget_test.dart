import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_siswa/core/network/api_client.dart';
import 'package:frontend_siswa/core/theme/app_theme.dart';
import 'package:frontend_siswa/main.dart';
import 'package:frontend_siswa/models/user_model.dart';
import 'package:frontend_siswa/routes/app_routes.dart';
import 'package:frontend_siswa/widgets/student_bottom_nav.dart';
import 'package:frontend_siswa/widgets/student_top_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ApiClient.instance.clearSession();
  });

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

    expect(find.textContaining('Selamat '), findsOneWidget);
    expect(find.text('Lanjutkan'), findsOneWidget);
    expect(find.text('Mulai mengerjakan'), findsOneWidget);
    expect(find.text('Beranda'), findsAtLeastNWidgets(1));
    expect(find.text('Kelas'), findsAtLeastNWidgets(1));
    expect(find.text('Absensi'), findsAtLeastNWidgets(1));
    expect(find.text('Jadwal'), findsAtLeastNWidgets(1));
    expect(find.text('Profil'), findsAtLeastNWidgets(1));

    await tester.scrollUntilVisible(
      find.text('Ringkasan Nilai'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ringkasan Nilai'), findsOneWidget);

    // Scroll slightly upward so auto-hide StudentBottomNav reappears cleanly
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 300));
    await tester.pumpAndSettle();

    // Open account dropdown from StudentTopBar avatar, then navigate to ProfileScreen
    await tester.tap(
      find.descendant(
        of: find.byType(StudentTopBar),
        matching: find.text('S'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Profil Saya'));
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
    await tester.tap(
      find.descendant(
        of: find.byType(StudentBottomNav),
        matching: find.text('Jadwal'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Mingguan'), findsOneWidget);
    expect(find.text('Kalender Bulanan'), findsOneWidget);

    // Switch to Profil tab and verify embedded ProfileScreen
    await tester.tap(
      find.descendant(
        of: find.byType(StudentBottomNav),
        matching: find.text('Profil'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Profil Belum Lengkap!'), findsOneWidget);

    // Switch to Kelas tab and verify ClassesScreen -> 6-tab ClassDetailScreen
    await tester.tap(
      find.descendant(
        of: find.byType(StudentBottomNav),
        matching: find.text('Kelas'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kelas Saya'), findsAtLeastNWidgets(1));
    expect(find.text('Pemrograman Web & Perangkat Bergerak'), findsOneWidget);

    await tester.tap(find.text('Pemrograman Web & Perangkat Bergerak'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas & Ujian'), findsOneWidget);
    expect(find.text('Pengumuman'), findsOneWidget);
    expect(find.text('Materi'), findsOneWidget);
    expect(find.text('Absen'), findsOneWidget);
    expect(find.text('Nilai'), findsOneWidget);
    expect(find.text('Orang'), findsOneWidget);

    // Switch to Nilai tab
    await tester.tap(find.text('Nilai'));
    await tester.pumpAndSettle();
    expect(find.text('RATA-RATA KELAS INI'), findsOneWidget);

    // Switch to Orang tab
    await tester.tap(find.text('Orang'));
    await tester.pumpAndSettle();
    expect(find.text('Guru'), findsOneWidget);
    expect(find.text('Siswa'), findsOneWidget);

    // Switch to Absen tab and verify QR Scanner dialogs
    await tester.tap(find.text('Absen'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Kehadiran Kelas'), findsOneWidget);
    expect(find.text('Scan QR Kehadiran'), findsOneWidget);

    await tester.tap(find.text('Scan QR Kehadiran'));
    await tester.pumpAndSettle();
    expect(find.text('Scan QR Absensi'), findsOneWidget);

    await tester.tap(find.text('Luar Lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('Lokasi di Luar Jangkauan'), findsOneWidget);
    await tester.tap(find.text('Coba Scan Lagi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('QR Nonaktif'));
    await tester.pumpAndSettle();
    expect(find.text('Kelas Tidak Ditemukan'), findsOneWidget);
    await tester.tap(find.text('Scan Ulang QR'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('QR Valid'));
    await tester.pumpAndSettle();
    expect(find.text('Biologi'), findsOneWidget);

    // Redirected directly to Absen tab on Biologi ClassDetailScreen
    expect(find.text('Riwayat Kehadiran Kelas'), findsAtLeastNWidgets(1));

    // Switch to Tugas & Ujian tab and open AssignmentQuizScreen
    await tester.tap(find.text('Tugas & Ujian'));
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

  test('ApiClient persists and restores student session across restarts', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ApiClient.instance.clearSession();
    expect(ApiClient.instance.isAuthenticated, isFalse);

    const UserModel user = UserModel(
      id: 'u-1',
      email: 'siswa@lingualoop.sch.id',
      username: 'siswa1',
      fullName: 'Budi Siswa',
      role: 'student',
    );
    await ApiClient.instance.setSession(token: 'sample-token', user: user);
    expect(ApiClient.instance.isAuthenticated, isTrue);

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), 'sample-token');
    expect(prefs.getString('auth_user_json'), isNotNull);

    await ApiClient.instance.clearSession();
    expect(ApiClient.instance.isAuthenticated, isFalse);
    expect(prefs.getString('auth_token'), isNull);

    await prefs.setString('auth_token', 'restored-token');
    await prefs.setString(
      'auth_user_json',
      '{"id":"u-1","email":"siswa@lingualoop.sch.id","username":"siswa1","full_name":"Budi Siswa","role":"student","is_active":true}',
    );
    final bool restored = await ApiClient.instance.restoreSession();
    expect(restored, isTrue);
    expect(ApiClient.instance.isAuthenticated, isTrue);
    expect(ApiClient.instance.currentUser?.fullName, 'Budi Siswa');

    await ApiClient.instance.clearSession();
  });
}
