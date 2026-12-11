import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/notification_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../../classes/models/class_models.dart';
import '../widgets/deadline_reminder_banner.dart';

enum _NotifType { task, announcement, grade, attendance }

class _NotificationItem {
  final String id;
  final _NotifType type;
  final String categoryLabel;
  final String subjectName;
  final String title;
  final String message;
  final String timeLabel;
  final String groupLabel;
  final bool isUrgent;
  final String? targetRoute;
  final String? targetId;
  bool isUnread;

  _NotificationItem({
    required this.id,
    required this.type,
    required this.categoryLabel,
    required this.subjectName,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.groupLabel,
    this.isUrgent = false,
    this.targetRoute,
    this.targetId,
    this.isUnread = false,
  });
}

/// Fitur 8: Halaman Notifikasi Tugas, Pengumuman, Nilai, dan Kehadiran.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final NotificationService _notificationService = NotificationService();
  String _selectedFilter = 'Semua';
  bool _isLoading = false;
  String? _errorMessage;
  LocalNotificationStatus? _reminderStatus;

  late final List<_NotificationItem> _items = <_NotificationItem>[
    _NotificationItem(
      id: 'n-1',
      type: _NotifType.task,
      categoryLabel: 'Tenggat H-1',
      subjectName: 'Pemrograman Web & Perangkat Bergerak',
      title: 'Kuis Pemahaman Konsep Bab 1',
      message:
          'Batas pengumpulan besok pukul 23:59 WIB. Segera kerjakan sebelum waktu habis.',
      timeLabel: '15 mnt lalu',
      groupLabel: 'Hari Ini',
      isUrgent: true,
      isUnread: true,
      targetRoute: AppRoutes.assignmentQuiz,
      targetId: 'asg-quiz-1',
    ),
    _NotificationItem(
      id: 'n-2',
      type: _NotifType.announcement,
      categoryLabel: 'Pengumuman',
      subjectName: 'Biologi',
      title: 'Persiapan Praktikum Struktur Sel',
      message:
          'Ratna Pertiwi, M.T. mengunggah panduan praktikum dan daftar kelompok baru.',
      timeLabel: '1 jam lalu',
      groupLabel: 'Hari Ini',
      isUnread: true,
      targetRoute: AppRoutes.classDetail,
      targetId: 'cls-bio',
    ),
    _NotificationItem(
      id: 'n-3',
      type: _NotifType.grade,
      categoryLabel: 'Nilai Keluar',
      subjectName: 'Biologi',
      title: 'Nilai Laporan Praktikum Telah Dirilis',
      message:
          'Kamu memperoleh nilai 92 untuk Laporan Praktikum Sel Bawang.',
      timeLabel: '3 jam lalu',
      groupLabel: 'Hari Ini',
      isUnread: true,
      targetRoute: AppRoutes.grades,
    ),
    _NotificationItem(
      id: 'n-4',
      type: _NotifType.attendance,
      categoryLabel: 'Kehadiran',
      subjectName: 'Basis Data',
      title: 'Absensi Pertemuan 4 Tercatat Hadir',
      message:
          'Kehadiranmu pada sesi pukul 08:30 WIB berhasil diverifikasi sistem.',
      timeLabel: 'Kemarin',
      groupLabel: 'Sebelumnya',
      targetRoute: AppRoutes.attendance,
    ),
    _NotificationItem(
      id: 'n-5',
      type: _NotifType.task,
      categoryLabel: 'Tugas Baru',
      subjectName: 'Matematika Terapan',
      title: 'Latihan Soal Matriks & Vektor',
      message:
          'Guru menambahkan 10 soal latihan baru dengan tenggat akhir minggu ini.',
      timeLabel: '2 hari lalu',
      groupLabel: 'Sebelumnya',
      targetRoute: AppRoutes.classDetail,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _refreshReminderStatus();
    if (ApiClient.instance.isAuthenticated) {
      _items.clear();
      _loadNotifications();
    }
  }

  Future<void> _refreshReminderStatus() async {
    final LocalNotificationStatus status =
        await LocalNotificationService.instance.getStatus();
    if (!mounted) return;
    setState(() => _reminderStatus = status);
  }

  Future<void> _requestOsPermission() async {
    await LocalNotificationService.instance.requestNotificationPermission();
    await _refreshReminderStatus();
  }

  Future<void> _requestExactAlarmPermission() async {
    await LocalNotificationService.instance.requestExactAlarmPermission();
    await _refreshReminderStatus();
  }

  Future<void> _triggerTestDeadlineBanner() async {
    final bool ok = await LocalNotificationService.instance
        .showTestDeadlineNotification(delaySeconds: 5);
    await _refreshReminderStatus();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Notifikasi H-1 jam dijadwalkan dalam 5 detik. Lock layar atau kembali ke beranda untuk melihat banner & lock screen.'
              : 'Izin notifikasi belum aktif di perangkat ini.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _loadNotifications() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final NotificationsPageData page =
          await _notificationService.fetchNotifications();
      if (!mounted) return;
      setState(() {
        _items
          ..clear()
          ..addAll(page.items.map(_mapRemoteItem));
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat daftar notifikasi.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  _NotificationItem _mapRemoteItem(StudentNotificationDTO dto) {
    final _NotifType t;
    switch (dto.type.toUpperCase()) {
      case 'TASK':
        t = _NotifType.task;
        break;
      case 'GRADE':
        t = _NotifType.grade;
        break;
      case 'ATTENDANCE':
        t = _NotifType.attendance;
        break;
      default:
        t = _NotifType.announcement;
        break;
    }
    return _NotificationItem(
      id: dto.id,
      type: t,
      categoryLabel: dto.categoryLabel,
      subjectName: dto.subjectName,
      title: dto.title,
      message: dto.message,
      timeLabel: dto.timeLabel,
      groupLabel: dto.groupLabel,
      isUrgent: dto.isUrgent,
      isUnread: !dto.isRead,
      targetRoute: dto.targetRoute,
      targetId: dto.targetId,
    );
  }

  int get _unreadCount => _items.where((_NotificationItem e) => e.isUnread).length;

  List<_NotificationItem> get _filteredItems {
    switch (_selectedFilter) {
      case 'Belum Dibaca':
        return _items.where((_NotificationItem e) => e.isUnread).toList();
      case 'Tugas':
        return _items
            .where((_NotificationItem e) => e.type == _NotifType.task)
            .toList();
      case 'Pengumuman':
        return _items
            .where((_NotificationItem e) => e.type == _NotifType.announcement)
            .toList();
      default:
        return _items;
    }
  }

  void _markAllAsRead() {
    setState(() {
      for (final _NotificationItem item in _items) {
        item.isUnread = false;
      }
    });
    AppSessionStore.instance.setUnreadNotificationsCount(0);
    if (ApiClient.instance.isAuthenticated) {
      _notificationService.markAllAsRead().catchError((_) {});
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi ditandai sudah dibaca.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onTapItem(_NotificationItem item) {
    final bool wasUnread = item.isUnread;
    setState(() => item.isUnread = false);
    if (wasUnread) {
      AppSessionStore.instance.setUnreadNotificationsCount(_unreadCount);
      if (ApiClient.instance.isAuthenticated) {
        _notificationService.markAsRead(item.id).catchError((_) {});
      }
    }
    final String? route = item.targetRoute;
    if (route == null || route.isEmpty) return;

    Object? arguments;
    if (route == AppRoutes.assignmentQuiz) {
      arguments = ClassAssignmentItem(
        id: (item.targetId != null && item.targetId!.isNotEmpty)
            ? item.targetId!
            : 'asg-1',
        title: item.title,
        typeLabel: item.categoryLabel.isNotEmpty ? item.categoryLabel : 'TUGAS',
        questionTypeLabel: 'Pilihan Ganda',
        status: 'active',
        deadlineText: item.timeLabel,
        durationMinutes: 30,
        totalQuestions: 10,
      );
    } else if (route == AppRoutes.classDetail) {
      final String classTargetId = item.targetId ?? '';
      arguments = StudentClassItem(
        id: classTargetId,
        classId: classTargetId,
        subjectName: item.subjectName.isNotEmpty ? item.subjectName : item.title,
        subjectCode: '',
        teacherName: 'Guru Mapel',
        major: 'Kelas Aktif',
        scheduleDay: '-',
        scheduleTime: '-',
        room: 'Ruang Kelas',
        accentColor: AppColors.primaryStrong,
        icon: Icons.menu_book_rounded,
      );
    }

    Navigator.pushNamed(context, route, arguments: arguments);
  }

  IconData _iconForType(_NotifType type) {
    switch (type) {
      case _NotifType.task:
        return Icons.assignment_outlined;
      case _NotifType.announcement:
        return Icons.campaign_outlined;
      case _NotifType.grade:
        return Icons.emoji_events_outlined;
      case _NotifType.attendance:
        return Icons.fact_check_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor =
        isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color mutedSurface =
        isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final List<_NotificationItem> filtered = _filteredItems;
    final List<_NotificationItem> todayItems = filtered
        .where((_NotificationItem e) => e.groupLabel == 'Hari Ini')
        .toList();
    final List<_NotificationItem> olderItems = filtered
        .where((_NotificationItem e) => e.groupLabel != 'Hari Ini')
        .toList();

    final List<String> filters = <String>[
      'Semua',
      'Belum Dibaca',
      'Tugas',
      'Pengumuman',
    ];

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        actions: <Widget>[
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllAsRead,
              child: const Text(
                'Tandai Dibaca',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryStrong,
                ),
              ),
            ),
          const SizedBox(width: 6),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: borderColor),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadNotifications,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: <Widget>[
            if (_isLoading) ...<Widget>[
              const LinearProgressIndicator(
                minHeight: 2.5,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
            ],
            if (_errorMessage != null) ...<Widget>[
              AppErrorBanner(
                message: _errorMessage!,
                onRetry: _loadNotifications,
              ),
              const SizedBox(height: 12),
            ],
            DeadlineReminderBanner(
              status: _reminderStatus,
              onTestTap: _triggerTestDeadlineBanner,
              onPermissionTap: _requestOsPermission,
              onExactAlarmTap: _requestExactAlarmPermission,
            ),
            const SizedBox(height: 14),
          // Filter bar bersih
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (BuildContext context, int idx) {
                final String filter = filters[idx];
                final bool isActive = _selectedFilter == filter;
                final String label = filter == 'Belum Dibaca' && _unreadCount > 0
                    ? 'Belum Dibaca ($_unreadCount)'
                    : filter;

                return Material(
                  color: isActive
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _selectedFilter = filter),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isActive ? AppColors.primary : borderColor,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? AppColors.primaryStrong
                              : mutedColor,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          if (filtered.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.notifications_none_rounded,
                    size: 40,
                    color: mutedColor,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _selectedFilter == 'Belum Dibaca'
                        ? 'Semua notifikasi sudah dibaca'
                        : 'Belum ada notifikasi di kategori ini',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pengingat tugas, pengumuman kelas, dan info nilai akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: mutedColor,
                    ),
                  ),
                ],
              ),
            )
          else ...<Widget>[
            if (todayItems.isNotEmpty) ...<Widget>[
              _buildGroupHeader('Hari Ini', titleColor),
              const SizedBox(height: 8),
              _buildGroupCard(
                items: todayItems,
                titleColor: titleColor,
                mutedColor: mutedColor,
                mutedSurface: mutedSurface,
                borderColor: borderColor,
              ),
              const SizedBox(height: 18),
            ],
            if (olderItems.isNotEmpty) ...<Widget>[
              _buildGroupHeader('Sebelumnya', titleColor),
              const SizedBox(height: 8),
              _buildGroupCard(
                items: olderItems,
                titleColor: titleColor,
                mutedColor: mutedColor,
                mutedSurface: mutedSurface,
                borderColor: borderColor,
              ),
            ],
          ],
        ],
        ),
      ),
    );
  }

  Widget _buildGroupHeader(String label, Color titleColor) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: titleColor,
      ),
    );
  }

  Widget _buildGroupCard({
    required List<_NotificationItem> items,
    required Color titleColor,
    required Color mutedColor,
    required Color mutedSurface,
    required Color borderColor,
  }) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: List<Widget>.generate(items.length, (int idx) {
          final _NotificationItem item = items[idx];
          final Color accentColor =
              item.isUrgent && item.isUnread
                  ? AppColors.danger
                  : (item.isUnread ? AppColors.primaryStrong : mutedColor);
          final Color iconBg = item.isUrgent && item.isUnread
              ? AppColors.danger.withValues(alpha: 0.1)
              : (item.isUnread
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : mutedSurface);

          return Column(
            children: <Widget>[
              InkWell(
                borderRadius: BorderRadius.vertical(
                  top: idx == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: idx == items.length - 1
                      ? const Radius.circular(16)
                      : Radius.zero,
                ),
                onTap: () => _onTapItem(item),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _iconForType(item.type),
                          size: 20,
                          color: accentColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    '${item.categoryLabel} • ${item.subjectName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: accentColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  item.timeLabel,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: mutedColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: item.isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.message,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: mutedColor,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.isUnread) ...<Widget>[
                        const SizedBox(width: 8),
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: item.isUrgent
                                ? AppColors.danger
                                : AppColors.primaryStrong,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (idx < items.length - 1)
                Divider(height: 1, color: borderColor),
            ],
          );
        }),
      ),
    );
  }
}
