/// Model ringkasan jadwal sesi hari ini pada halaman Beranda.
class HomeScheduleItem {
  final String timeRange;
  final String subject;
  final String roomAndTeacher;
  final bool isOngoing;

  const HomeScheduleItem({
    required this.timeRange,
    required this.subject,
    required this.roomAndTeacher,
    this.isOngoing = false,
  });
}
