import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/responsive.dart';
import '../../../routes/app_routes.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_error_banner.dart';
import '../../classes/models/class_models.dart';
import '../../grades/models/grade_models.dart';
import '../data/home_preview_data.dart';
import '../models/home_models.dart';
import '../widgets/home_continue_card.dart';
import '../widgets/home_grade_summary_card.dart';
import '../widgets/home_next_session_card.dart';
import '../widgets/home_recent_announcements_section.dart';
import '../widgets/home_upcoming_tasks_section.dart';
import '../widgets/home_welcome_banner.dart';

/// Fitur 2: Halaman Beranda / Dashboard Siswa identik dengan `Student/Dashboard/index.jsx`.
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
  List<HomeScheduleItem> _schedules = HomePreviewData.schedules;
  List<HomeTaskItem> _tasks = HomePreviewData.tasks;
  List<HomeAnnouncementItem> _announcements = HomePreviewData.announcements;
  List<StudentClassItem> _enrolledClasses = <StudentClassItem>[];

  double? _gradeAverage = 88.4;
  int _kkm = 75;
  int _passedCount = 4;
  String? _lowestSubjectName;
  double? _lowestScore;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _studentName = AppSessionStore.instance.displayName;
      _className = '-';
      _totalSubjects = 0;
      _schedules = <HomeScheduleItem>[];
      _tasks = <HomeTaskItem>[];
      _announcements = <HomeAnnouncementItem>[];
      _gradeAverage = null;
      _passedCount = 0;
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
      final Future<StudentDashboardData> dashboardFuture =
          _service.fetchDashboard();
      final Future<StudentGradesData?> gradesFuture = _service
          .fetchGrades()
          .then<StudentGradesData?>((StudentGradesData g) => g)
          .catchError((_) => null);
      final Future<List<StudentClassItem>> classesFuture = _service
          .fetchClasses()
          .then<List<StudentClassItem>>((StudentClassesData c) => c.items)
          .catchError((_) => _enrolledClasses);

      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        dashboardFuture,
        gradesFuture,
        classesFuture,
      ]);
      if (!mounted) return;

      final StudentDashboardData data = results[0] as StudentDashboardData;
      final StudentGradesData? grades = results[1] as StudentGradesData?;
      final List<StudentClassItem> classes =
          results[2] as List<StudentClassItem>;

      SubjectGradeSummary? lowest;
      if (grades != null && grades.subjects.isNotEmpty) {
        for (final SubjectGradeSummary s in grades.subjects) {
          if (lowest == null || s.averageScore < lowest.averageScore) {
            lowest = s;
          }
        }
      }

      setState(() {
        _studentName = data.studentName;
        _className = data.className;
        _totalSubjects = data.totalSubjects;
        _schedules = data.todaySchedule;
        _tasks = data.upcomingTasks;
        _announcements = data.recentAnnouncements;
        _enrolledClasses = classes;
        if (grades != null) {
          _gradeAverage = grades.subjects.isEmpty ? null : grades.overallAverage;
          _kkm = grades.kkm;
          _passedCount = grades.passedCount;
          _totalSubjects =
              grades.subjects.isNotEmpty ? grades.subjects.length : _totalSubjects;
          _lowestSubjectName = lowest?.subjectName;
          _lowestScore = lowest?.averageScore;
        }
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
    final String questionType = AppHelpers.questionTypeLabel(
      submissionType: task.submissionType,
      typeLabel: task.typeLabel,
    );
    Navigator.pushNamed(
      context,
      AppRoutes.assignmentQuiz,
      arguments: ClassAssignmentItem(
        id: task.id,
        title: task.title,
        typeLabel: task.typeLabel,
        questionTypeLabel: questionType,
        status: 'active',
        deadlineText: task.deadlineText,
        deadlineAt: task.deadlineAt,
        durationMinutes: 0,
        totalQuestions: task.questionsCount,
      ),
    );
  }

  void _openAnnouncementClass(HomeAnnouncementItem ann) {
    StudentClassItem? matched;
    for (final StudentClassItem item in _enrolledClasses) {
      if ((ann.subjectClassId.isNotEmpty && item.id == ann.subjectClassId) ||
          (ann.subjectId.isNotEmpty && item.subjectId == ann.subjectId) ||
          item.subjectName.toLowerCase() == ann.subjectName.toLowerCase()) {
        matched = item;
        break;
      }
    }
    Navigator.pushNamed(
      context,
      AppRoutes.classDetail,
      arguments: matched ??
          StudentClassItem(
            id: ann.subjectClassId.isNotEmpty
                ? ann.subjectClassId
                : (ann.subjectId.isNotEmpty ? ann.subjectId : ann.classId),
            classId: ann.classId,
            subjectId: ann.subjectId,
            subjectName: ann.subjectName,
            subjectCode: '',
            teacherName: ann.teacherName,
            major: _className,
            scheduleDay: '-',
            scheduleTime: '-',
            room: '-',
            accentColor: AppColors.primaryStrong,
            icon: Icons.menu_book_rounded,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final HomeTaskItem? primaryTask = _tasks.isNotEmpty ? _tasks.first : null;
    final List<HomeTaskItem> otherTasks =
        _tasks.length > 1 ? _tasks.sublist(1) : <HomeTaskItem>[];
    final bool isExpanded = AppResponsive.isExpanded(context);

    final Widget mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HomeWelcomeBanner(
          studentName: _studentName,
          pendingTasksCount: _tasks.length,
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
        const SizedBox(height: 18),
        HomeContinueCard(
          task: primaryTask,
          onStartTask: _openTaskDetail,
          onBrowseClasses: widget.onGoToClasses,
        ),
        if (!isExpanded) ...<Widget>[
          const SizedBox(height: 18),
          HomeNextSessionCard(
            schedules: _schedules,
            onOpenSchedule: widget.onGoToSchedule,
          ),
        ],
        if (otherTasks.isNotEmpty) ...<Widget>[
          const SizedBox(height: 20),
          HomeUpcomingTasksSection(
            tasks: otherTasks,
            onTaskTap: _openTaskDetail,
            onSeeAllTap: widget.onGoToClasses,
          ),
        ],
        const SizedBox(height: 20),
        HomeRecentAnnouncementsSection(
          announcements: _announcements,
          onAnnouncementTap: _openAnnouncementClass,
        ),
        if (!isExpanded) ...<Widget>[
          const SizedBox(height: 20),
          HomeGradeSummaryCard(
            average: _gradeAverage,
            kkm: _kkm,
            passedCount: _passedCount,
            totalCount: _totalSubjects,
            lowestSubjectName: _lowestSubjectName,
            lowestScore: _lowestScore,
            onDetailTap: widget.onGoToGrades ?? widget.onGoToClasses,
          ),
        ],
      ],
    );

    final Widget listView = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppResponsive.pagePadding(context),
      children: <Widget>[
        AppResponsive.constrain(
          maxWidth: 1120,
          child: isExpanded
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 7, child: mainColumn),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          HomeNextSessionCard(
                            schedules: _schedules,
                            onOpenSchedule: widget.onGoToSchedule,
                          ),
                          const SizedBox(height: 20),
                          HomeGradeSummaryCard(
                            average: _gradeAverage,
                            kkm: _kkm,
                            passedCount: _passedCount,
                            totalCount: _totalSubjects,
                            lowestSubjectName: _lowestSubjectName,
                            lowestScore: _lowestScore,
                            onDetailTap:
                                widget.onGoToGrades ?? widget.onGoToClasses,
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : mainColumn,
        ),
      ],
    );

    final Widget body = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadDashboard,
      child: listView,
    );

    if (!widget.showAppBar) return body;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightCanvas,
      appBar: AppBar(title: const Text('Beranda')),
      body: body,
    );
  }
}
