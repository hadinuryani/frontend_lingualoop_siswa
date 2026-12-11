/// Konstanta URL & endpoint API LinguaLoop.
/// Catatan untuk HP fisik (USB debugging): gunakan IP lokal laptop (misal `http://192.168.x.x:8080/api/v1`)
/// atau jalankan `adb reverse tcp:8080 tcp:8080` agar `http://localhost:8080/api/v1` langsung tembus ke backend laptop.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://backendlingualoop-production.up.railway.app/api/v1';

  // Auth & File
  static const String login = '/auth/login';
  static const String uploadFile = '/files/upload';

  // Student Portal
  static const String studentDashboard = '/student-portal/dashboard';
  static const String studentSchedules = '/student-portal/schedules';
  static const String studentClasses = '/student-portal/classes';
  static String studentClassDetail(String subjectClassId) =>
      '/student-portal/classes/$subjectClassId';
  static const String studentGrades = '/student-portal/grades';
  static const String studentReportCard = '/student-portal/report-card';
  static const String studentProfile = '/student-portal/profile';
  static const String studentChangePassword = '/student-portal/change-password';

  // Class Modules (Shared Authenticated)
  static String classAnnouncements(String classId) =>
      '/classes/$classId/announcements';
  static String announcementComments(String announcementId) =>
      '/announcements/$announcementId/comments';
  static String votePoll(String pollId) => '/announcements/polls/$pollId/vote';
  static String classMaterials(String classId) => '/classes/$classId/materials';
  static String classAssignments(String classId) =>
      '/classes/$classId/assignments';
  static String assignmentDetail(String assignmentId) =>
      '/assignments/$assignmentId';
  static String submitAssignment(String assignmentId) =>
      '/assignments/$assignmentId/submit';

  // Attendance
  static const String scanAttendanceQr = '/attendance/scan';
  static const String myAttendance = '/attendance/my';
  static String myClassAttendance(String classId, {String? subjectId}) {
    if (subjectId != null && subjectId.isNotEmpty) {
      return '/attendance/my/classes/$classId?subject_id=$subjectId';
    }
    return '/attendance/my/classes/$classId';
  }

  static const String leaveRequests = '/attendance/leave-requests';

  // Notifications
  static String notifications({String filter = 'all'}) =>
      '/notifications?filter=$filter';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String markAllNotificationsRead = '/notifications/read-all';
}
