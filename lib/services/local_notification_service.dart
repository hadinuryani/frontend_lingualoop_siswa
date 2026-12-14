import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../features/classes/models/class_models.dart';
import '../features/home/widgets/home_upcoming_tasks_section.dart';
import '../routes/app_routes.dart';

/// Data ringkas satu tugas untuk dijadwalkan sebagai pengingat lokal H-1 jam.
class DeadlineReminderTask {
  final String id;
  final String title;
  final String subjectName;
  final String typeLabel;
  final String deadlineText;
  final DateTime? deadlineAt;
  final bool isCompleted;

  const DeadlineReminderTask({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.typeLabel,
    required this.deadlineText,
    this.deadlineAt,
    this.isCompleted = false,
  });
}

/// Status izin dan jumlah pengingat deadline lokal yang sedang terjadwal.
class LocalNotificationStatus {
  final bool notificationsEnabled;
  final bool exactAlarmAllowed;
  final int pendingCount;

  const LocalNotificationStatus({
    required this.notificationsEnabled,
    required this.exactAlarmAllowed,
    required this.pendingCount,
  });
}

/// Service notifikasi lokal OS (Heads-up banner, Notification drawer, & Lock screen)
/// untuk pengingat otomatis 1 jam sebelum tenggat pengumpulan tugas.
class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  static const String deadlineChannelId = 'lingualoop_deadline_reminders';
  static const String deadlineChannelName = 'Pengingat Deadline Tugas';
  static const String deadlineChannelDescription =
      'Menampilkan banner pengingat 1 jam sebelum tenggat pengumpulan tugas & kuis.';
  static const int testNotificationId = 999001;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;
  bool _permissionsRequested = false;
  String? _pendingLaunchPayload;
  final Set<int> _trackedScheduledIds = <int>{};
  final Set<int> _shownNearDeadlineIds = <int>{};

  Future<void> initialize({GlobalKey<NavigatorState>? navigatorKey}) async {
    if (navigatorKey != null) {
      _navigatorKey = navigatorKey;
    }
    if (_initialized || kIsWeb) return;

    _configureLocalTimeZone();

    try {
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('ic_stat_lingualoop');
      const DarwinInitializationSettings darwinSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );

      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          _handlePayload(response.payload);
        },
      );

      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          deadlineChannelId,
          deadlineChannelName,
          description: deadlineChannelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          showBadge: true,
        ),
      );

      final NotificationAppLaunchDetails? launchDetails =
          await _plugin.getNotificationAppLaunchDetails();
      if ((launchDetails?.didNotificationLaunchApp ?? false) &&
          (launchDetails?.notificationResponse?.payload?.isNotEmpty ?? false)) {
        _pendingLaunchPayload = launchDetails!.notificationResponse!.payload;
      }

      _initialized = true;
    } on MissingPluginException {
      // Aman diabaikan pada environment test headless tanpa channel native.
    } on PlatformException {
      // Hindari crash jika inisialisasi platform gagal.
    } on Error catch (e) {
      if (e is AssertionError) rethrow;
      // Abaikan LateInitializationError ketika plugin native tidak teregistrasi di widget test.
    }
  }

  /// Menjalankan navigasi deep-link jika aplikasi dibuka dari ketukan notifikasi.
  void consumePendingLaunchIfReady() {
    final String? payload = _pendingLaunchPayload;
    if (payload == null || payload.isEmpty) return;
    _pendingLaunchPayload = null;
    _handlePayload(payload);
  }

  /// Meminta izin notifikasi runtime (Android 13+ / iOS) saat dibutuhkan.
  Future<bool> requestNotificationPermission() async {
    if (kIsWeb) return false;
    await initialize();
    return _guardPlugin<bool>(() async {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        return await androidPlugin.requestNotificationsPermission() ?? false;
      }

      final IOSFlutterLocalNotificationsPlugin? iosPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosPlugin != null) {
        return await iosPlugin.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return false;
    }, false);
  }

  /// Membuka pengaturan izin Exact Alarm Android 14+ bila user ingin jadwal presisi detik.
  Future<bool> requestExactAlarmPermission() async {
    if (kIsWeb) return false;
    await initialize();
    return _guardPlugin<bool>(() async {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      return await androidPlugin?.requestExactAlarmsPermission() ?? false;
    }, false);
  }

  Future<LocalNotificationStatus> getStatus() async {
    const LocalNotificationStatus emptyStatus = LocalNotificationStatus(
      notificationsEnabled: false,
      exactAlarmAllowed: false,
      pendingCount: 0,
    );
    if (kIsWeb) return emptyStatus;
    await initialize();
    if (!_initialized) return emptyStatus;
    return _guardPlugin<LocalNotificationStatus>(() async {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final bool enabled =
          await androidPlugin?.areNotificationsEnabled() ?? true;
      final bool exact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      final List<PendingNotificationRequest> pending =
          await _plugin.pendingNotificationRequests();
      return LocalNotificationStatus(
        notificationsEnabled: enabled,
        exactAlarmAllowed: exact,
        pendingCount: pending.length,
      );
    }, emptyStatus);
  }

  /// Menyinkronkan pengingat H-1 jam dari daftar tugas Beranda.
  Future<void> syncUpcomingTaskReminders(List<HomeTaskItem> tasks) async {
    await syncTaskDeadlineReminders(
      tasks
          .map(
            (HomeTaskItem t) => DeadlineReminderTask(
              id: t.id,
              title: t.title,
              subjectName: t.subject,
              typeLabel: t.typeLabel,
              deadlineText: t.deadlineText,
              deadlineAt: t.deadlineAt,
            ),
          )
          .toList(),
      cancelRemoved: true,
    );
  }

  /// Menyinkronkan pengingat H-1 jam dari daftar tugas satu mata pelajaran.
  Future<void> syncClassAssignmentReminders(
    String subjectName,
    List<ClassAssignmentItem> assignments,
  ) async {
    await syncTaskDeadlineReminders(
      assignments
          .map(
            (ClassAssignmentItem a) => DeadlineReminderTask(
              id: a.id,
              title: a.title,
              subjectName: subjectName,
              typeLabel: a.typeLabel,
              deadlineText: a.deadlineText,
              deadlineAt: a.deadlineAt,
              isCompleted: a.status != 'active',
            ),
          )
          .toList(),
      cancelRemoved: false,
    );
  }

  /// Menjadwalkan atau membatalkan pengingat H-1 jam sesuai daftar tugas terbaru.
  Future<void> syncTaskDeadlineReminders(
    List<DeadlineReminderTask> tasks, {
    bool cancelRemoved = false,
  }) async {
    if (kIsWeb) return;
    await initialize();
    if (!_initialized) return;

    if (!_permissionsRequested) {
      _permissionsRequested = true;
      await requestNotificationPermission();
    }

    final Set<int> activeIds = <int>{};
    for (final DeadlineReminderTask task in tasks) {
      if (task.id.isEmpty) continue;
      final int notifId = notificationIdForTask(task.id);
      if (!task.isCompleted && task.deadlineAt != null) {
        activeIds.add(notifId);
      }
      await _scheduleOrCancelTask(task, notifId);
    }

    if (cancelRemoved) {
      final List<int> staleIds = _trackedScheduledIds
          .where((int id) => !activeIds.contains(id))
          .toList();
      for (final int id in staleIds) {
        await _safeCancel(id);
        _trackedScheduledIds.remove(id);
      }
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (taskId.isEmpty || kIsWeb) return;
    final int id = notificationIdForTask(taskId);
    _trackedScheduledIds.remove(id);
    _shownNearDeadlineIds.remove(id);
    await _safeCancel(id);
  }

  /// Memicu notifikasi uji coba untuk memverifikasi Heads-up banner, Drawer, dan Lock screen.
  Future<bool> showTestDeadlineNotification({int delaySeconds = 5}) async {
    if (kIsWeb) return false;
    await initialize();
    if (!_initialized) return false;

    final bool granted = await requestNotificationPermission();
    if (!granted) {
      final LocalNotificationStatus status = await getStatus();
      if (!status.notificationsEnabled) return false;
    }

    const String sampleSubject = 'Pemrograman Web';
    const String sampleTitle = 'Kuis Pemahaman Konsep Bab 1';
    final String notifTitle = _buildDeadlineHeading(sampleSubject);
    const String sampleBody =
        '$sampleTitle akan berakhir 1 jam lagi. Segera selesaikan sebelum batas pengumpulan ditutup.';
    final String payload = jsonEncode(<String, String>{
      'route': AppRoutes.assignmentQuiz,
      'id': 'asg-quiz-1',
      'title': sampleTitle,
      'typeLabel': 'QUIZ',
      'deadlineText': 'Kurang dari 1 jam lagi',
    });

    final NotificationDetails details = _buildNotificationDetails(
      title: notifTitle,
      bigBody: sampleBody,
    );

    return _guardPlugin<bool>(() async {
      if (delaySeconds <= 0) {
        await _plugin.show(
          id: testNotificationId,
          title: notifTitle,
          body: sampleBody,
          notificationDetails: details,
          payload: payload,
        );
      } else {
        final tz.TZDateTime triggerAt = tz.TZDateTime.now(
          tz.local,
        ).add(Duration(seconds: delaySeconds));
        final AndroidScheduleMode mode = await _resolveScheduleMode();
        await _plugin.zonedSchedule(
          id: testNotificationId,
          title: notifTitle,
          body: sampleBody,
          scheduledDate: triggerAt,
          notificationDetails: details,
          androidScheduleMode: mode,
          payload: payload,
        );
      }
      return true;
    }, false);
  }

  /// Menghasilkan ID integer 31-bit deterministik agar konsisten lintas restart app.
  static int notificationIdForTask(String taskId) {
    int hash = 5381;
    for (final int unit in taskId.codeUnits) {
      hash = ((hash * 33) ^ unit) & 0x7FFFFFFF;
    }
    if (hash == 0 || hash == testNotificationId) {
      hash += 1;
    }
    return hash;
  }

  Future<void> _scheduleOrCancelTask(
    DeadlineReminderTask task,
    int notifId,
  ) async {
    if (task.isCompleted || task.deadlineAt == null) {
      _trackedScheduledIds.remove(notifId);
      await _safeCancel(notifId);
      return;
    }

    final DateTime nowUtc = DateTime.now().toUtc();
    final DateTime deadlineUtc = task.deadlineAt!.toUtc();
    if (!deadlineUtc.isAfter(nowUtc)) {
      _trackedScheduledIds.remove(notifId);
      await _safeCancel(notifId);
      return;
    }

    final DateTime triggerUtc = deadlineUtc.subtract(const Duration(hours: 1));
    final String body =
        '${task.title} berakhir ${task.deadlineText}. Segera kumpulkan sebelum waktu habis.';
    final String payload = jsonEncode(<String, String>{
      'route': AppRoutes.assignmentQuiz,
      'id': task.id,
      'title': task.title,
      'typeLabel': task.typeLabel,
      'deadlineText': task.deadlineText,
    });
    final bool isNear = !triggerUtc.isAfter(nowUtc);
    final String notifTitle = _buildDeadlineHeading(task.subjectName);
    final NotificationDetails details = _buildNotificationDetails(
      title: notifTitle,
      bigBody: body,
    );

    await _guardPlugin<void>(() async {
      if (!isNear) {
        final tz.TZDateTime tzTrigger = tz.TZDateTime.from(triggerUtc, tz.local);
        final AndroidScheduleMode mode = await _resolveScheduleMode();
        await _plugin.zonedSchedule(
          id: notifId,
          title: notifTitle,
          body: body,
          scheduledDate: tzTrigger,
          notificationDetails: details,
          androidScheduleMode: mode,
          payload: payload,
        );
        _trackedScheduledIds.add(notifId);
      } else {
        await _safeCancel(notifId);
        if (_shownNearDeadlineIds.add(notifId)) {
          await _plugin.show(
            id: notifId,
            title: notifTitle,
            body: body,
            notificationDetails: details,
            payload: payload,
          );
        }
      }
    }, null);
  }

  Future<AndroidScheduleMode> _resolveScheduleMode() async {
    return _guardPlugin<AndroidScheduleMode>(() async {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final bool canExact =
          await androidPlugin?.canScheduleExactNotifications() ?? false;
      return canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    }, AndroidScheduleMode.inexactAllowWhileIdle);
  }

  static String _buildDeadlineHeading(String subjectName) {
    final String trimmed = subjectName.trim();
    if (trimmed.isEmpty) return 'Tugas H-1';
    return 'Tugas $trimmed H-1';
  }

  NotificationDetails _buildNotificationDetails({
    required String bigBody,
    String? title,
  }) {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      deadlineChannelId,
      deadlineChannelName,
      channelDescription: deadlineChannelDescription,
      icon: 'ic_stat_lingualoop',
      color: const Color(0xFF3EAFB5),
      subText: 'LinguaLoop Siswa',
      category: AndroidNotificationCategory.reminder,
      importance: Importance.max,
      priority: Priority.max,
      visibility: NotificationVisibility.public,
      ticker: 'Pengingat Deadline LinguaLoop',
      playSound: true,
      enableVibration: true,
      autoCancel: true,
      channelShowBadge: true,
      styleInformation: BigTextStyleInformation(
        bigBody,
        contentTitle: title,
        summaryText: 'LinguaLoop Siswa',
      ),
    );

    const DarwinNotificationDetails darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      presentBanner: true,
      presentList: true,
    );

    return NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  Future<void> _safeCancel(int id) async {
    await _guardPlugin<void>(() => _plugin.cancel(id: id), null);
  }

  Future<T> _guardPlugin<T>(Future<T> Function() action, T fallback) async {
    try {
      return await action();
    } on MissingPluginException {
      return fallback;
    } on PlatformException {
      return fallback;
    } on Error catch (e) {
      if (e is AssertionError) rethrow;
      return fallback;
    }
  }

  void _configureLocalTimeZone() {
    tz.initializeTimeZones();
    final int offsetMinutes = DateTime.now().timeZoneOffset.inMinutes;
    final String locationName;
    if (offsetMinutes == 420) {
      locationName = 'Asia/Jakarta';
    } else if (offsetMinutes == 480) {
      locationName = 'Asia/Makassar';
    } else if (offsetMinutes == 540) {
      locationName = 'Asia/Jayapura';
    } else {
      locationName =
          _findLocationByOffset(offsetMinutes) ?? 'Asia/Jakarta';
    }
    tz.setLocalLocation(tz.getLocation(locationName));
  }

  String? _findLocationByOffset(int offsetMinutes) {
    for (final tz.Location loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset.inMinutes == offsetMinutes) {
        return loc.name;
      }
    }
    return null;
  }

  void _handlePayload(String? rawPayload) {
    if (rawPayload == null || rawPayload.isEmpty) return;
    final NavigatorState? navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      _pendingLaunchPayload = rawPayload;
      return;
    }

    try {
      final Object? decoded = jsonDecode(rawPayload);
      if (decoded is! Map<String, dynamic>) return;
      final String route = decoded['route']?.toString() ?? '';
      if (route != AppRoutes.assignmentQuiz) return;

      final String typeLabel = decoded['typeLabel']?.toString() ?? 'TUGAS';
      final String typeLower = typeLabel.toLowerCase();
      final String questionType =
          typeLower.contains('quiz') || typeLower.contains('kuis')
              ? 'Pilihan Ganda'
              : 'Essay & Upload';

      navigator.pushNamed(
        AppRoutes.assignmentQuiz,
        arguments: ClassAssignmentItem(
          id: decoded['id']?.toString() ?? '',
          title: decoded['title']?.toString() ?? 'Tugas Kelas',
          typeLabel: typeLabel,
          questionTypeLabel: questionType,
          status: 'active',
          deadlineText: decoded['deadlineText']?.toString() ?? '-',
          durationMinutes: 0,
          totalQuestions: 0,
        ),
      );
    } catch (_) {
      // Abaikan payload korup.
    }
  }
}
