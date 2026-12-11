import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../core/state/app_session_store.dart';
import '../core/utils/json_helpers.dart';

class StudentNotificationDTO {
  final String id;
  final String type;
  final String categoryLabel;
  final String subjectName;
  final String title;
  final String message;
  final String timeLabel;
  final String groupLabel;
  final bool isUrgent;
  final String? targetRoute;
  final String? targetId;
  bool isRead;

  StudentNotificationDTO({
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
    this.isRead = false,
  });
}

class NotificationsPageData {
  final int unreadCount;
  final List<StudentNotificationDTO> items;

  const NotificationsPageData({
    required this.unreadCount,
    required this.items,
  });
}

/// Service fitur Notifikasi Siswa terintegrasi dengan [AppSessionStore].
class NotificationService {
  final ApiClient _client;

  NotificationService({ApiClient? client})
      : _client = client ?? ApiClient.instance;

  Future<NotificationsPageData> fetchNotifications({
    String filter = 'all',
  }) async {
    final Map<String, dynamic> res = await _client.get(
      ApiConstants.notifications(filter: filter),
    );
    final Map<String, dynamic> data = JsonHelpers.asMap(res['data']);
    final int unreadCount = JsonHelpers.integer(data['unreadCount']);
    AppSessionStore.instance.setUnreadNotificationsCount(unreadCount);

    final List<StudentNotificationDTO> items =
        JsonHelpers.asList(data['items']).map((Map<String, dynamic> m) {
      return StudentNotificationDTO(
        id: JsonHelpers.str(m['id']),
        type: JsonHelpers.str(m['type'], fallback: 'ANNOUNCEMENT'),
        categoryLabel: JsonHelpers.str(m['categoryLabel']),
        subjectName: JsonHelpers.str(m['subjectName']),
        title: JsonHelpers.str(m['title']),
        message: JsonHelpers.str(m['message']),
        timeLabel: JsonHelpers.str(m['timeLabel']),
        groupLabel: JsonHelpers.str(m['groupLabel'], fallback: 'Hari Ini'),
        isUrgent: m['isUrgent'] == true,
        isRead: m['isRead'] == true,
        targetRoute: m['targetRoute']?.toString(),
        targetId: m['targetId']?.toString(),
      );
    }).toList();

    return NotificationsPageData(unreadCount: unreadCount, items: items);
  }

  Future<void> markAsRead(String id) async {
    await _client.patch(ApiConstants.markNotificationRead(id));
    AppSessionStore.instance.decrementUnreadNotifications();
  }

  Future<void> markAllAsRead() async {
    await _client.post(ApiConstants.markAllNotificationsRead);
    AppSessionStore.instance.setUnreadNotificationsCount(0);
  }
}
