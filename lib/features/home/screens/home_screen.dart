import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_error_banner.dart';
import '../../classes/models/class_models.dart';
import '../data/home_preview_data.dart';
import '../widgets/home_recent_announcements_section.dart';
import '../widgets/home_stats_row.dart';
import '../widgets/home_today_schedule_card.dart';
import '../widgets/home_upcoming_tasks_section.dart';
import '../widgets/home_welcome_banner.dart';

/// Fitur 2: Halaman Beranda / Dashboard Siswa terhubung ke `GET /student-portal/dashboard`.
class HomeScreen extends StatefulWidget {
  final bool showAppBar;
  final VoidCallback? onGoToSchedule;
  final VoidCallback? onGoToClasses;
  final VoidCallback? onGoToGrades;

  const HomeScreen({
    super.key,
    this.showAppBar = true,
    this.onGoToSchedule,
    this.onGoToClasses,
    this.onGoToGrades,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StudentPortalService _service = StudentPortalService();

  String _studentName = 'Siswa LinguaLoop';
  String _className = 'XI RPL 1';
  int _totalSubjects = 8;
  int _pendingTasks = HomePreviewData.tasks.length;
  List<HomeScheduleItem> _schedules = HomePreviewData.schedules;
  List<HomeTaskItem> _tasks = HomePreviewData.tasks;
  List<HomeAnnouncementItem> _announcements = HomePreviewData.announcements;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _studentName = AppSessionStore.instance.displayName;
      _className = '-';
      _totalSubjects = 0;
      _pendingTasks = 0;
      _schedules = <HomeScheduleItem>[];
      _tasks = <HomeTaskItem>[];
      _announcements = <HomeAnnouncementItem>[];
      _loadDashboard();
    } else if (ApiClient.instance.currentUser != null) {
      _studentName = AppSessionStore.instance.displayName;
    }
  }

  Future<void> _loadDashboard() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final StudentDashboardData data = await _service.fetchDashboard();
      if (!mounted) return;
      setState(() {
        _studentName = data.studentName;
        _className = data.className;
        _totalSubjects = data.totalSubjects;
        _pendingTasks = data.pendingTasks;
        _schedules = data.todaySchedule;
        _tasks = data.upcomingTasks;
        _announcements = data.recentAnnouncements;
      });
      AppSessionStore.instance.updateDisplayName(data.studentName);
      LocalNotificationService.instance.syncUpcomingTaskReminders(
        data.upcomingTasks,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat data beranda.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _openTaskDetail(HomeTaskItem task) {
    final String typeLower = task.typeLabel.toLowerCase();
    final String questionType =
        typeLower.contains('quiz') || typeLower.contains('kuis')
            ? 'Pilihan Ganda'
            : 'Essay & Upload';
    Navigator.pushNamed(
      context,
      AppRoutes.assignmentQuiz,
      arguments: ClassAssignmentItem(
        id: task.id.isNotEmpty ? task.id : 'asg-1',
        title: task.title,
        typeLabel: task.typeLabel,
        questionTypeLabel: questionType,
        status: 'active',
        deadlineText: task.deadlineText,
        durationMinutes: 30,
        totalQuestions: 10,
      ),
    );
  }

  void _openAnnouncementClass(HomeAnnouncementItem ann) {
    Navigator.pushNamed(
      context,
      AppRoutes.classDetail,
      arguments: StudentClassItem(
        id: ann.id,
        subjectName: ann.subjectName,
        subjectCode: '',
        teacherName: ann.teacherName,
        major: _className,
        scheduleDay: '-',
        scheduleTime: '-',
        room: 'Ruang Kelas',
        accentColor: AppColors.primary,
        icon: Icons.menu_book_rounded,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget listView = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
      children: <Widget>[
        HomeWelcomeBanner(
          studentName: _studentName,
          className: _className,
          onScheduleTap: widget.onGoToSchedule,
        ),
        if (_isLoading) ...<Widget>[
          const SizedBox(height: 10),
          const LinearProgressIndicator(
            minHeight: 2.5,
            color: AppColors.primary,
          ),
        ],
        if (_errorMessage != null) ...<Widget>[
          const SizedBox(height: 12),
          AppErrorBanner(
            message: _errorMessage!,
            onRetry: _loadDashboard,
          ),
        ],
        const SizedBox(height: 16),
        HomeStatsRow(
          totalSubjects: _totalSubjects,
          pendingTasks: _pendingTasks,
          onClassesTap: widget.onGoToClasses,
          onGradesTap: widget.onGoToClasses,
        ),
        const SizedBox(height: 16),
        HomeTodayScheduleCard(
          schedules: _schedules,
          onSeeAllTap: widget.onGoToSchedule,
        ),
        const SizedBox(height: 20),
        HomeUpcomingTasksSection(
          tasks: _tasks,
          onSeeAllTap: widget.onGoToClasses,
          onTaskTap: _openTaskDetail,
        ),
        const SizedBox(height: 12),
        HomeRecentAnnouncementsSection(
          announcements: _announcements,
          onAnnouncementTap: _openAnnouncementClass,
        ),
      ],
    );

    final Widget content = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadDashboard,
      child: listView,
    );

    if (!widget.showAppBar) return content;

    return Scaffold(
      appBar: AppBar(title: const Text('Beranda')),
      body: content,
    );
  }
}
