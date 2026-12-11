import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import '../core/network/api_client.dart';
import '../core/state/app_session_store.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/classes/screens/classes_screen.dart';
import '../features/grades/screens/grades_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/schedule/screens/schedule_screen.dart';
import '../routes/app_routes.dart';
import '../services/local_notification_service.dart';
import '../services/notification_service.dart';
import 'student_bottom_nav.dart';
import 'student_top_bar.dart';

/// Shell utama setelah siswa login (padanan `TeacherLayout.jsx` versi mobile):
/// - `StudentTopBar` di atas
/// - Konten tab aktif di tengah (`IndexedStack`)
/// - `StudentBottomNav` di bawah dengan auto-hide saat scroll turun
class StudentMainShell extends StatefulWidget {
  const StudentMainShell({super.key});

  @override
  State<StudentMainShell> createState() => _StudentMainShellState();
}

class _StudentMainShellState extends State<StudentMainShell> {
  int _currentIndex = 0;
  bool _isNavVisible = true;

  @override
  void initState() {
    super.initState();
    LocalNotificationService.instance.initialize(
      navigatorKey: AppNavigator.key,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalNotificationService.instance.consumePendingLaunchIfReady();
    });
    if (ApiClient.instance.currentUser != null) {
      AppSessionStore.instance.setUser(ApiClient.instance.currentUser);
    }
    if (ApiClient.instance.isAuthenticated) {
      NotificationService().fetchNotifications().catchError(
            (_) => const NotificationsPageData(
              unreadCount: 0,
              items: <StudentNotificationDTO>[],
            ),
          );
    }
  }

  static const List<StudentNavItem> _navItems = [
    StudentNavItem(
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    StudentNavItem(
      label: 'Jadwal',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    StudentNavItem(
      label: 'Kelas',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
    StudentNavItem(
      label: 'Nilai',
      icon: Icons.emoji_events_outlined,
      activeIcon: Icons.emoji_events_rounded,
    ),
    StudentNavItem(
      label: 'Absensi',
      icon: Icons.fact_check_outlined,
      activeIcon: Icons.fact_check_rounded,
    ),
  ];

  static const List<String> _pageTitles = [
    'Beranda',
    'Jadwal Pelajaran',
    'Kelas & Mapel',
    'Rekap Nilai',
    'Absensi & Izin',
  ];

  late final List<Widget> _pages = [
    HomeScreen(
      showAppBar: false,
      onGoToSchedule: () => _selectTab(1),
      onGoToClasses: () => _selectTab(2),
      onGoToGrades: () => _selectTab(3),
    ),
    const ScheduleScreen(showAppBar: false),
    const ClassesScreen(showAppBar: false),
    const GradesScreen(showAppBar: false),
    const AttendanceScreen(showAppBar: false),
  ];

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
      _isNavVisible = true;
    });
    if (index == 4) {
      Navigator.pushNamed(context, AppRoutes.attendanceScanner);
    }
  }

  bool _handleScrollNotification(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.reverse && _isNavVisible) {
      setState(() => _isNavVisible = false);
    } else if (notification.direction == ScrollDirection.forward && !_isNavVisible) {
      setState(() => _isNavVisible = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: AnimatedBuilder(
          animation: AppSessionStore.instance,
          builder: (BuildContext context, Widget? _) {
            final AppSessionStore session = AppSessionStore.instance;
            return StudentTopBar(
              title: _pageTitles[_currentIndex],
              subtitle: 'LinguaLoop Siswa',
              studentName: session.displayName,
              hasUnreadNotifications: session.hasUnreadNotifications,
              onNotificationTap: () =>
                  Navigator.pushNamed(context, AppRoutes.notifications),
              onProfileTap: () =>
                  Navigator.pushNamed(context, AppRoutes.profile),
            );
          },
        ),
      ),
      body: NotificationListener<UserScrollNotification>(
        onNotification: _handleScrollNotification,
        child: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: StudentBottomNav(
        currentIndex: _currentIndex,
        items: _navItems,
        isVisible: _isNavVisible,
        onTap: _selectTab,
      ),
    );
  }
}
