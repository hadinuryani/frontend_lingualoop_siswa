import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/responsive.dart';
import '../../../routes/app_routes.dart';
import '../../../services/attendance_service.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_error_banner.dart';
import '../../attendance/widgets/leave_request_bottom_sheet.dart';
import '../../grades/models/grade_models.dart';
import '../data/class_preview_data.dart';
import '../models/class_models.dart';
import '../widgets/class_announcements_tab.dart';
import '../widgets/class_assignments_tab.dart';
import '../widgets/class_attendance_tab.dart';
import '../widgets/class_grades_tab.dart';
import '../widgets/class_materials_tab.dart';
import '../widgets/class_people_tab.dart';

/// Fitur 4.1: Halaman Detail Kelas Siswa identik 6 tab pada `ClassDetail.jsx` di web React:
/// Tugas & Ujian | Pengumuman | Materi | Absen | Nilai | Orang
class ClassDetailScreen extends StatefulWidget {
  const ClassDetailScreen({super.key});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  final StudentPortalService _portalService = StudentPortalService();
  final AttendanceService _attendanceService = AttendanceService();

  static const List<String> _tabLabels = <String>[
    'Tugas & Ujian',
    'Pengumuman',
    'Materi',
    'Absen',
    'Nilai',
    'Orang',
  ];

  late StudentClassItem _activeClass;
  bool _initialized = false;
  bool _isLoadingRemote = false;
  String? _errorMessage;
  int _selectedTabIndex = 0;

  late List<ClassAnnouncementItem> _announcements;
  late List<ClassMaterialItem> _materials;
  late List<ClassAssignmentItem> _assignments;
  late List<ClassMeetingAttendanceItem> _attendanceMeetings;
  SubjectGradeSummary? _subjectGrade;
  late ClassMembersData _members;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final Object? args = ModalRoute.of(context)?.settings.arguments;
    if (args is ClassDetailRouteArgs) {
      _activeClass = args.classItem;
      _selectedTabIndex =
          args.initialTabIndex.clamp(0, _tabLabels.length - 1);
    } else if (args is StudentClassItem) {
      _activeClass = args;
    } else if (ApiClient.instance.isAuthenticated) {
      _activeClass = const StudentClassItem(
        id: '',
        subjectName: 'Memuat Kelas...',
        subjectCode: '',
        teacherName: '-',
        major: '-',
        scheduleDay: '-',
        scheduleTime: '-',
        room: '-',
        accentColor: AppColors.primaryStrong,
        icon: Icons.class_outlined,
      );
    } else {
      _activeClass = ClassPreviewData.fallbackClass;
    }
    if (ApiClient.instance.isAuthenticated) {
      _announcements = <ClassAnnouncementItem>[];
      _materials = <ClassMaterialItem>[];
      _assignments = <ClassAssignmentItem>[];
      _attendanceMeetings = <ClassMeetingAttendanceItem>[];
      _members = const ClassMembersData(
        teachers: <ClassMemberItem>[],
        students: <ClassMemberItem>[],
      );
      _loadRemoteClassDetail();
    } else {
      _announcements = ClassPreviewData.announcementsFor(_activeClass);
      _materials = ClassPreviewData.materialsFor(_activeClass);
      _assignments =
          List<ClassAssignmentItem>.from(ClassPreviewData.assignments);
      _attendanceMeetings = List<ClassMeetingAttendanceItem>.from(
        ClassPreviewData.attendanceMeetings,
      );
      _members = ClassMembersData(
        teachers: <ClassMemberItem>[
          ClassMemberItem(
            id: 'teacher-preview',
            fullName: _activeClass.teacherName,
            roleLabel: 'Guru Pengampu',
          ),
        ],
        students: <ClassMemberItem>[
          ClassMemberItem(
            id: 'student-me',
            fullName: AppSessionStore.instance.displayName,
            nis: 'S-20001',
            isMe: true,
          ),
        ],
      );
    }
  }

  Future<StudentClassItem?> _resolveActiveClassIfNeeded() async {
    final bool needsHydration = _activeClass.classId.isEmpty ||
        _activeClass.teacherName.trim().isEmpty ||
        _activeClass.teacherName == 'Guru Mapel' ||
        _activeClass.teacherName == '-' ||
        _activeClass.room == 'Kelas' ||
        _activeClass.room == 'Ruang Kelas' ||
        _activeClass.room == '-';
    if (!needsHydration) return _activeClass;

    final StudentClassesData classesData = await _portalService.fetchClasses();
    for (final StudentClassItem item in classesData.items) {
      if ((_activeClass.id.isNotEmpty &&
              (item.id == _activeClass.id ||
                  item.subjectId == _activeClass.id ||
                  item.classId == _activeClass.id)) ||
          (_activeClass.classId.isNotEmpty &&
              item.classId == _activeClass.classId) ||
          (_activeClass.subjectId.isNotEmpty &&
              item.subjectId == _activeClass.subjectId) ||
          (_activeClass.subjectName.isNotEmpty &&
              _activeClass.subjectName != 'Memuat Kelas...' &&
              item.subjectName.toLowerCase() ==
                  _activeClass.subjectName.toLowerCase())) {
        return item;
      }
    }
    return _activeClass.classId.isNotEmpty ? _activeClass : null;
  }

  Future<void> _loadRemoteClassDetail() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoadingRemote = true;
      _errorMessage = null;
    });

    try {
      final StudentClassItem? resolved = await _resolveActiveClassIfNeeded();
      if (resolved == null || resolved.classId.isEmpty) {
        if (mounted) {
          setState(() {
            _isLoadingRemote = false;
            _errorMessage = 'Data kelas tidak ditemukan untuk akun ini.';
          });
        }
        return;
      }

      StudentProfileData? profile;
      try {
        profile = await _portalService.fetchProfile();
      } catch (_) {}

      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        _portalService.fetchClassAnnouncements(resolved.classId),
        _portalService.fetchClassMaterials(resolved.classId),
        _portalService.fetchClassAssignments(resolved.classId),
        _attendanceService.fetchClassAttendance(
          classId: resolved.classId,
          subjectId: resolved.subjectId.isEmpty ? null : resolved.subjectId,
        ),
        _portalService
            .fetchGrades()
            .catchError((_) => StudentGradesData.empty),
        _portalService.fetchClassMembers(
          classId: resolved.classId,
          subjectClassId: resolved.id,
          subjectId: resolved.subjectId.isEmpty ? null : resolved.subjectId,
          teacherName: resolved.teacherName,
          teacherPhoto: resolved.teacherPhoto,
          teacherEmail: resolved.teacherEmail,
          teacherPhone: resolved.teacherPhone,
          teacherNip: resolved.teacherNip,
          homeroomTeacher: resolved.homeroomTeacher,
          myStudentId: profile?.id,
          myFullName: profile?.fullName,
          myNis: profile?.nis,
          myPhoto: profile?.photo,
        ),
      ]);

      if (!mounted) return;
      final List<ClassAssignmentItem> remoteAssignments =
          results[2] as List<ClassAssignmentItem>;
      final StudentGradesData gradesData = results[4] as StudentGradesData;
      SubjectGradeSummary? matchedGrade;
      for (final SubjectGradeSummary g in gradesData.subjects) {
        if (g.subjectId == resolved.subjectId ||
            g.subjectName.toLowerCase() == resolved.subjectName.toLowerCase()) {
          matchedGrade = g;
          break;
        }
      }

      setState(() {
        _activeClass = resolved;
        _announcements = results[0] as List<ClassAnnouncementItem>;
        _materials = results[1] as List<ClassMaterialItem>;
        _assignments = remoteAssignments;
        _attendanceMeetings = results[3] as List<ClassMeetingAttendanceItem>;
        _subjectGrade = matchedGrade;
        _members = results[5] as ClassMembersData;
      });
      LocalNotificationService.instance.syncClassAssignmentReminders(
        resolved.subjectName,
        remoteAssignments,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat detail kelas dari server.');
    } finally {
      if (mounted) {
        setState(() => _isLoadingRemote = false);
      }
    }
  }

  Future<void> _handleVotePoll(
    ClassAnnouncementItem target,
    String optionId,
  ) async {
    final int idx =
        _announcements.indexWhere((ClassAnnouncementItem a) => a.id == target.id);
    if (idx < 0) return;

    final String? previousOptionId = target.userVotedOptionId;
    if (previousOptionId == optionId) return;

    if (ApiClient.instance.isAuthenticated &&
        (target.pollId == null || target.pollId!.isEmpty)) {
      _showSnack('Polling tidak memiliki ID valid dari server.', isError: true);
      return;
    }

    final ClassAnnouncementItem previousSnapshot = _announcements[idx];
    final List<ClassPollOption> updatedOptions = target.pollOptions.map((o) {
      int votes = o.votes;
      if (o.id == previousOptionId && votes > 0) {
        votes -= 1;
      }
      if (o.id == optionId) {
        votes += 1;
      }
      return ClassPollOption(id: o.id, text: o.text, votes: votes);
    }).toList();

    setState(() {
      _announcements[idx] = ClassAnnouncementItem(
        id: target.id,
        pollId: target.pollId,
        authorName: target.authorName,
        date: target.date,
        content: target.content,
        attachments: target.attachments,
        pollQuestion: target.pollQuestion,
        pollOptions: updatedOptions,
        userVotedOptionId: optionId,
        comments: target.comments,
      );
    });

    if (ApiClient.instance.isAuthenticated) {
      try {
        await _portalService.votePoll(
          pollId: target.pollId!,
          optionId: optionId,
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _announcements[idx] = previousSnapshot);
        _showSnack(e.message, isError: true);
      } catch (_) {
        if (!mounted) return;
        setState(() => _announcements[idx] = previousSnapshot);
        _showSnack('Gagal mengirim suara polling.', isError: true);
      }
    }
  }

  Future<void> _handleAddComment(
    ClassAnnouncementItem target,
    String content,
  ) async {
    final int idx =
        _announcements.indexWhere((ClassAnnouncementItem a) => a.id == target.id);
    if (idx < 0) return;

    final ClassAnnouncementItem previousSnapshot = _announcements[idx];
    final List<ClassCommentItem> updatedComments = <ClassCommentItem>[
      ...target.comments,
      ClassCommentItem(
        authorName: AppSessionStore.instance.displayName,
        date: 'Baru saja',
        content: content,
      ),
    ];

    setState(() {
      _announcements[idx] = ClassAnnouncementItem(
        id: target.id,
        pollId: target.pollId,
        authorName: target.authorName,
        date: target.date,
        content: target.content,
        attachments: target.attachments,
        pollQuestion: target.pollQuestion,
        pollOptions: target.pollOptions,
        userVotedOptionId: target.userVotedOptionId,
        comments: updatedComments,
      );
    });

    if (ApiClient.instance.isAuthenticated) {
      try {
        await _portalService.postAnnouncementComment(
          announcementId: target.id,
          content: content,
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _announcements[idx] = previousSnapshot);
        _showSnack(e.message, isError: true);
      } catch (_) {
        if (!mounted) return;
        setState(() => _announcements[idx] = previousSnapshot);
        _showSnack('Gagal mengirim komentar.', isError: true);
      }
    }
  }

  Future<void> _openLeaveRequest() async {
    final Object? created = await showLeaveRequestBottomSheet(
      context,
      attendanceService: _attendanceService,
    );
    if (!mounted || created == null) return;
    _showSnack('Pengajuan izin berhasil dikirim.');
  }

  Future<void> _showAttachmentFeedback(ClassAttachment att) async {
    final String? resolved = AppHelpers.resolveMediaUrl(
      att.url.isNotEmpty ? att.url : (att.sizeOrUrl.startsWith('http') || att.sizeOrUrl.startsWith('/') ? att.sizeOrUrl : null),
      ApiConstants.baseUrl,
    );
    if (resolved != null && resolved.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: resolved));
      if (!mounted) return;
      _showSnack('Tautan lampiran disalin: ${att.name}');
      return;
    }
    _showSnack('Tautan lampiran belum tersedia untuk ${att.name}.');
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.danger : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgCanvas = isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color cardColor = isDark ? AppColors.darkCard : AppColors.lightCard;
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final int pendingTasksCount = _assignments
        .where((ClassAssignmentItem a) => a.status == 'active')
        .length;
    final int kkm = _subjectGrade?.kkm ?? _activeClass.kkm;
    final double? avgScore = (_subjectGrade != null &&
            _subjectGrade!.assessments.isNotEmpty)
        ? _subjectGrade!.averageScore
        : _activeClass.averageScore;

    final List<int> tabCounts = <int>[
      pendingTasksCount,
      _announcements.length,
      _materials.length,
      0,
      0,
      _members.teachers.length + _members.students.length,
    ];

    return Scaffold(
      backgroundColor: bgCanvas,
      body: Column(
        children: <Widget>[
          // Header Gradient Teal identik ClassDetail.jsx
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  Color(0xFF2C8C91),
                  Color(0xFF206E73),
                  Color(0xFF134E4A),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            AppHelpers.subjectMonogram(_activeClass.subjectCode),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                _activeClass.subjectName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${_activeClass.teacherName} · ${_activeClass.major}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _HeaderStatBox(
                              icon: Icons.assignment_outlined,
                              label: 'Tugas Aktif',
                              value: '$pendingTasksCount',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _HeaderStatBox(
                              icon: Icons.emoji_events_outlined,
                              label: 'Rata-rata · KKM $kkm',
                              value: avgScore == null
                                  ? '–'
                                  : avgScore.toStringAsFixed(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Chip-style Tab Bar (6 Tabs identik ClassDetail.jsx)
          Container(
            height: 54,
            decoration: BoxDecoration(
              color: cardColor,
              border: Border(bottom: BorderSide(color: borderColor)),
            ),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              itemCount: _tabLabels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int i) {
                final bool isActive = _selectedTabIndex == i;
                final int count = tabCounts[i];
                return InkWell(
                  onTap: () => setState(() => _selectedTabIndex = i),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF2B8A8F)
                          : (isDark ? AppColors.darkBg : Colors.white),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isActive
                            ? const Color(0xFF2B8A8F)
                            : borderColor,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          _tabLabels[i],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isActive ? Colors.white : bodyColor,
                          ),
                        ),
                        if (count > 0) ...<Widget>[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.white.withValues(alpha: 0.22)
                                  : (isDark
                                      ? AppColors.darkSurface
                                      : AppColors.lightSurfaceMuted),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$count',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: isActive ? Colors.white : bodyColor,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          if (_isLoadingRemote)
            const LinearProgressIndicator(
              minHeight: 2.5,
              color: AppColors.primary,
            ),
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: AppErrorBanner(
                message: _errorMessage!,
                onRetry: _loadRemoteClassDetail,
              ),
            ),

          Expanded(
            child: AppResponsive.constrain(
              maxWidth: 960,
              child: IndexedStack(
              index: _selectedTabIndex,
              children: <Widget>[
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRemoteClassDetail,
                  child: ClassAssignmentsTab(
                    assignments: _assignments,
                    onOpenAssignment: (ClassAssignmentItem item) {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.assignmentQuiz,
                        arguments: item,
                      );
                    },
                  ),
                ),
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRemoteClassDetail,
                  child: ClassAnnouncementsTab(
                    announcements: _announcements,
                    onVotePoll: _handleVotePoll,
                    onAddComment: _handleAddComment,
                    onTapAttachment: _showAttachmentFeedback,
                  ),
                ),
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRemoteClassDetail,
                  child: ClassMaterialsTab(
                    materials: _materials,
                    onTapAttachment: _showAttachmentFeedback,
                  ),
                ),
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRemoteClassDetail,
                  child: ClassAttendanceTab(
                    meetings: _attendanceMeetings,
                    onScanQrTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.attendanceScanner,
                    ),
                    onLeaveRequestTap: _openLeaveRequest,
                  ),
                ),
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRemoteClassDetail,
                  child: ClassGradesTab(
                    subjectGrade: _subjectGrade,
                    fallbackKkm: kkm,
                  ),
                ),
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadRemoteClassDetail,
                  child: ClassPeopleTab(members: _members),
                ),
              ],
            ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderStatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _HeaderStatBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.85)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
