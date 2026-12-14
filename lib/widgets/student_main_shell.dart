import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import '../core/network/api_client.dart';
import '../core/state/app_session_store.dart';
import '../core/theme/app_colors.dart';
import '../features/attendance/screens/attendance_screen.dart';
import '../features/auth/screens/profile_screen.dart';
import '../features/classes/screens/classes_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/schedule/screens/schedule_screen.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/local_notification_service.dart';
import '../services/notification_service.dart';
import '../services/student_portal_service.dart';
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
      StudentPortalService().fetchProfile().then((StudentProfileData p) {
        AppSessionStore.instance.updateDisplayName(p.fullName);
        AppSessionStore.instance.updateAvatarUrl(p.photo);
        ApiClient.instance.updateCachedUser(
          fullName: p.fullName,
          avatarUrl: p.photo,
        );
      }).catchError((_) {});
    }
  }

  static const List<StudentNavItem> _navItems = [
    StudentNavItem(
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    StudentNavItem(
      label: 'Kelas',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
    ),
    StudentNavItem(
      label: 'Absensi',
      icon: Icons.qr_code_scanner_rounded,
      activeIcon: Icons.qr_code_scanner_rounded,
    ),
    StudentNavItem(
      label: 'Jadwal',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_month_rounded,
    ),
    StudentNavItem(
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  static const List<String> _pageTitles = [
    'Beranda',
    'Kelas Saya',
    'Absensi & Izin',
    'Jadwal Pelajaran',
    'Profil Saya',
  ];

  late final List<Widget> _pages = [
    HomeScreen(
      showAppBar: false,
      onGoToSchedule: () => _selectTab(3),
      onGoToClasses: () => _selectTab(1),
      onGoToGrades: () => _selectTab(1),
    ),
    const ClassesScreen(showAppBar: false),
    const AttendanceScreen(showAppBar: false),
    const ScheduleScreen(showAppBar: false),
    const ProfileScreen(showAppBar: false),
  ];

  void _selectTab(int index) {
    if (index != _currentIndex || !_isNavVisible) {
      setState(() {
        _currentIndex = index;
        _isNavVisible = true;
      });
    }
    if (index == 2) {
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

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi Keluar',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari sesi LinguaLoop ini?',
            style: TextStyle(fontSize: 13),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Ya, Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (_) => false,
      );
    }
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
              studentName: session.displayName,
              username: session.user?.username ?? 'siswa',
              avatarUrl: session.avatarUrl,
              hasUnreadNotifications: session.hasUnreadNotifications,
              onNotificationTap: () =>
                  Navigator.pushNamed(context, AppRoutes.notifications),
              onProfileTap: () =>
                  Navigator.pushNamed(context, AppRoutes.profile),
              onLogoutTap: _confirmLogout,
            );
          },
        ),
      ),
      body: NotificationListener<UserScrollNotification>(
        onNotification: _handleScrollNotification,
        child: _SmoothIndexedStack(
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

class _SmoothIndexedStack extends StatefulWidget {
  final int index;
  final List<Widget> children;

  const _SmoothIndexedStack({
    required this.index,
    required this.children,
  });

  @override
  State<_SmoothIndexedStack> createState() => _SmoothIndexedStackState();
}

class _SmoothIndexedStackState extends State<_SmoothIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  int _previousIndex = 0;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _previousIndex = widget.index;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1.0,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant _SmoothIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) {
      _previousIndex = oldWidget.index;
      _direction = widget.index > oldWidget.index ? 1 : -1;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curved,
      builder: (BuildContext context, Widget? _) {
        final bool animating = _controller.isAnimating;
        final double t = _curved.value;

        return Stack(
          fit: StackFit.expand,
          children: List<Widget>.generate(widget.children.length, (int i) {
            final bool isCurrent = i == widget.index;
            final bool isPrev = animating && i == _previousIndex;
            final bool offstage = !isCurrent && !isPrev;

            Widget child = widget.children[i];
            if (animating && isCurrent) {
              child = Opacity(
                opacity: t,
                child: FractionalTranslation(
                  translation: Offset(0.03 * _direction * (1 - t), 0),
                  child: child,
                ),
              );
            } else if (isPrev) {
              child = Opacity(
                opacity: 1 - t,
                child: FractionalTranslation(
                  translation: Offset(-0.02 * _direction * t, 0),
                  child: child,
                ),
              );
            }

            return Offstage(
              offstage: offstage,
              child: IgnorePointer(
                ignoring: !isCurrent,
                child: TickerMode(
                  enabled: isCurrent || isPrev,
                  child: child,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
