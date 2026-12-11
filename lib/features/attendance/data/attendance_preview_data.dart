import '../models/attendance_models.dart';

/// Data fallback absensi & izin siswa untuk mode preview / test.
class AttendancePreviewData {
  AttendancePreviewData._();

  static const List<AttendanceRecordItem> records = <AttendanceRecordItem>[
    AttendanceRecordItem(
      id: 'att-1',
      subjectName: 'Biologi',
      meetingTitle: 'Mekanisme Transpor Membran Sel',
      meetingNumber: 3,
      dateText: '03 Agu 2026',
      timeText: '07:04 WIB',
      status: 'H',
    ),
    AttendanceRecordItem(
      id: 'att-2',
      subjectName: 'Biologi',
      meetingTitle: 'Struktur Sel Prokariotik & Eukariotik',
      meetingNumber: 2,
      dateText: '27 Jul 2026',
      timeText: '07:02 WIB',
      status: 'H',
    ),
    AttendanceRecordItem(
      id: 'att-3',
      subjectName: 'Kimia',
      meetingTitle: 'Struktur Atom & Konfigurasi Elektron',
      meetingNumber: 2,
      dateText: '25 Jul 2026',
      timeText: '09:15 WIB',
      status: 'I',
      note: 'Dispensasi Lomba Sains',
    ),
    AttendanceRecordItem(
      id: 'att-4',
      subjectName: 'Bahasa Inggris',
      meetingTitle: 'Academic Presentation Practice',
      meetingNumber: 1,
      dateText: '21 Jul 2026',
      timeText: '10:20 WIB',
      status: 'H',
    ),
    AttendanceRecordItem(
      id: 'att-5',
      subjectName: 'Biologi',
      meetingTitle: 'Kontrak Belajar & Pengenalan Biologi Sel',
      meetingNumber: 1,
      dateText: '20 Jul 2026',
      timeText: '-',
      status: 'A',
    ),
  ];

  static const List<AttendanceLeaveItem> leaveRequests =
      <AttendanceLeaveItem>[
    AttendanceLeaveItem(
      id: 'lv-1',
      subjectName: 'Kimia',
      type: 'I',
      dateText: '25 Jul 2026',
      reason: 'Mengikuti persiapan olimpiade tingkat kota.',
      approvalStatus: 'Disetujui',
    ),
  ];
}
