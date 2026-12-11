import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/attendance_service.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_error_banner.dart';
import '../data/class_preview_data.dart';
import '../models/class_models.dart';
import '../widgets/class_announcements_tab.dart';
import '../widgets/class_assignments_tab.dart';
import '../widgets/class_attendance_tab.dart';
import '../widgets/class_materials_tab.dart';

/// Fitur 4.1: Halaman Detail Kelas Siswa (4 Tab: Pengumuman, Materi, Tugas, Kehadiran).
class ClassDetailScreen extends StatefulWidget {
  const ClassDetailScreen({super.key});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  final StudentPortalService _portalService = StudentPortalService();
  final AttendanceService _attendanceService = AttendanceService();

  static const List<String> _tabLabels = <String>[
    'Pengumuman',
    'Materi',
    'Tugas',
    'Kehadiran',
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final Object? args = ModalRoute.of(context)?.settings.arguments;
    _activeClass =
        args is StudentClassItem ? args : ClassPreviewData.fallbackClass;
    if (ApiClient.instance.isAuthenticated) {
      _announcements = <ClassAnnouncementItem>[];
      _materials = <ClassMaterialItem>[];
      _assignments = <ClassAssignmentItem>[];
      _attendanceMeetings = <ClassMeetingAttendanceItem>[];
      _loadRemoteClassDetail();
    } else {
      _announcements = ClassPreviewData.announcementsFor(_activeClass);
      _materials = ClassPreviewData.materialsFor(_activeClass);
      _assignments =
          List<ClassAssignmentItem>.from(ClassPreviewData.assignments);
      _attendanceMeetings = List<ClassMeetingAttendanceItem>.from(
        ClassPreviewData.attendanceMeetings,
      );
    }
  }

  Future<StudentClassItem> _resolveActiveClassIfNeeded() async {
    if (_activeClass.classId.isNotEmpty) return _activeClass;

    final StudentClassesData classesData = await _portalService.fetchClasses();
    for (final StudentClassItem item in classesData.items) {
      if ((_activeClass.id.isNotEmpty && item.id == _activeClass.id) ||
          item.subjectName.toLowerCase() ==
              _activeClass.subjectName.toLowerCase()) {
        return item;
      }
    }
    return classesData.items.isNotEmpty ? classesData.items.first : _activeClass;
  }

  Future<void> _loadRemoteClassDetail() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoadingRemote = true;
      _errorMessage = null;
    });

    try {
      final StudentClassItem resolved = await _resolveActiveClassIfNeeded();
      if (resolved.classId.isEmpty) {
        if (mounted) {
          setState(() => _isLoadingRemote = false);
        }
        return;
      }

      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        _portalService.fetchClassAnnouncements(resolved.classId),
        _portalService.fetchClassMaterials(resolved.classId),
        _portalService.fetchClassAssignments(resolved.classId),
        _attendanceService.fetchClassAttendance(
          classId: resolved.classId,
          subjectId: resolved.subjectId.isEmpty ? null : resolved.subjectId,
        ),
      ]);

      if (!mounted) return;
      final List<ClassAssignmentItem> remoteAssignments =
          results[2] as List<ClassAssignmentItem>;
      setState(() {
        _activeClass = resolved;
        _announcements = results[0] as List<ClassAnnouncementItem>;
        _materials = results[1] as List<ClassMaterialItem>;
        _assignments = remoteAssignments;
        _attendanceMeetings = results[3] as List<ClassMeetingAttendanceItem>;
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

    if (ApiClient.instance.isAuthenticated &&
        target.pollId != null &&
        target.pollId!.isNotEmpty) {
      try {
        await _portalService.votePoll(
          pollId: target.pollId!,
          optionId: optionId,
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        _showSnack(e.message, isError: true);
      } catch (_) {
        if (!mounted) return;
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
        _showSnack(e.message, isError: true);
      } catch (_) {
        if (!mounted) return;
        _showSnack('Gagal mengirim komentar.', isError: true);
      }
    }
  }

  void _showAttachmentFeedback(ClassAttachment att) {
    final String actionWord = att.type == 'link' ? 'Membuka tautan' : 'Mengunduh';
    _showSnack('$actionWord: ${att.name}');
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
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgCanvas,
      appBar: AppBar(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _activeClass.subjectName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            Text(
              '${_activeClass.teacherName} • ${_activeClass.major}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: bodyColor),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(45),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: borderColor),
                bottom: BorderSide(color: borderColor),
              ),
            ),
            child: Row(
              children: List<Widget>.generate(_tabLabels.length, (int i) {
                final bool isActive = _selectedTabIndex == i;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedTabIndex = i),
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isActive
                                ? AppColors.primary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        _tabLabels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w600,
                          color: isActive ? AppColors.primaryStrong : bodyColor,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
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
            child: IndexedStack(
              index: _selectedTabIndex,
              children: <Widget>[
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
                  child: ClassAttendanceTab(
                    meetings: _attendanceMeetings,
                    onScanQrTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.attendanceScanner,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
