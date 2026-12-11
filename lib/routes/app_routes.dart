import 'package:material_ui/material_ui.dart';
import '../features/attendance/screens/attendance_qr_scanner_screen.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/profile_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/classes/screens/assignment_quiz_screen.dart';
import '../features/classes/screens/class_detail_screen.dart';
import '../features/classes/screens/classes_screen.dart';
import '../features/grades/screens/grades_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/report_card/screens/report_card_screen.dart';
import '../features/schedule/screens/schedule_screen.dart';
import '../widgets/student_main_shell.dart';

/// Key navigator global untuk deep-link dari notifikasi sistem OS.
class AppNavigator {
  AppNavigator._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
}

/// Daftar route halaman aplikasi siswa (padanan `src/routes/index.jsx` di React).
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String main = '/main';
  static const String login = '/login';
  static const String profile = '/profile';
  static const String home = '/home';
  static const String schedule = '/schedule';
  static const String classes = '/classes';
  static const String classDetail = '/classes/detail';
  static const String assignmentQuiz = '/classes/assignment';
  static const String grades = '/grades';
  static const String attendance = '/attendance';
  static const String attendanceScanner = '/attendance/scanner';
  static const String reportCard = '/report-card';
  static const String notifications = '/notifications';

  static const String initialRoute = splash;

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        main: (_) => const StudentMainShell(),
        login: (_) => const LoginScreen(),
        profile: (_) => const ProfileScreen(),
        home: (_) => const HomeScreen(),
        schedule: (_) => const ScheduleScreen(),
        classes: (_) => const ClassesScreen(),
        classDetail: (_) => const ClassDetailScreen(),
        assignmentQuiz: (_) => const AssignmentQuizScreen(),
        grades: (_) => const GradesScreen(),
        attendance: (_) => const AttendanceScreen(),
        attendanceScanner: (_) => const AttendanceQrScannerScreen(),
        reportCard: (_) => const ReportCardScreen(),
        notifications: (_) => const NotificationsScreen(),
      };

  static List<Route<dynamic>> generateInitialRoutes(String initialRouteName) {
    final WidgetBuilder builder =
        routes[initialRouteName] ?? routes[initialRoute]!;
    return <Route<dynamic>>[
      MaterialPageRoute<dynamic>(
        settings: RouteSettings(name: initialRouteName),
        builder: builder,
      ),
    ];
  }
}
