/// Satu catatan kehadiran siswa pada pertemuan suatu mata pelajaran.
class AttendanceRecordItem {
  final String id;
  final String subjectName;
  final String meetingTitle;
  final int meetingNumber;
  final String dateText;
  final String timeText;
  final String status; // 'H' | 'I' | 'S' | 'A'
  final String? note;

  const AttendanceRecordItem({
    required this.id,
    required this.subjectName,
    required this.meetingTitle,
    required this.meetingNumber,
    required this.dateText,
    required this.timeText,
    required this.status,
    this.note,
  });
}

/// Pengajuan izin atau sakit yang dikirim siswa.
class AttendanceLeaveItem {
  final String id;
  final String subjectName;
  final String type; // 'I' | 'S'
  final String dateText;
  final String reason;
  final String approvalStatus; // 'Menunggu' | 'Disetujui'

  const AttendanceLeaveItem({
    required this.id,
    required this.subjectName,
    required this.type,
    required this.dateText,
    required this.reason,
    this.approvalStatus = 'Menunggu',
  });
}
