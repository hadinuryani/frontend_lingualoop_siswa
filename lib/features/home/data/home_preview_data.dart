import '../widgets/home_recent_announcements_section.dart';
import '../widgets/home_today_schedule_card.dart';
import '../widgets/home_upcoming_tasks_section.dart';

/// Data fallback preview untuk Beranda saat belum login / mode pengujian lokal.
class HomePreviewData {
  HomePreviewData._();

  static const List<HomeScheduleItem> schedules = <HomeScheduleItem>[
    HomeScheduleItem(
      timeRange: '07:00 - 08:30',
      subject: 'Pemrograman Web',
      roomAndTeacher: 'Lab RPL 1 • Ratna Pertiwi, M.T.',
      isOngoing: true,
    ),
    HomeScheduleItem(
      timeRange: '08:30 - 10:00',
      subject: 'Basis Data',
      roomAndTeacher: 'R. 204 • Hendra Wijaya, S.ST.',
    ),
    HomeScheduleItem(
      timeRange: '10:15 - 11:45',
      subject: 'Bahasa Inggris',
      roomAndTeacher: 'R. 102 • Siti Aminah, S.Pd.',
    ),
  ];

  static const List<HomeTaskItem> tasks = <HomeTaskItem>[
    HomeTaskItem(
      id: 'preview-task-1',
      title: 'Latihan 3: REST API & State Management',
      subject: 'Pemrograman Web',
      typeLabel: 'LATIHAN',
      deadlineText: 'Besok, 23:59',
      isUrgent: true,
    ),
    HomeTaskItem(
      id: 'preview-task-2',
      title: 'Kuis Normalisasi & Relasi Tabel SQL',
      subject: 'Basis Data',
      typeLabel: 'QUIZ',
      deadlineText: '3 hari lagi',
    ),
  ];

  static const List<HomeAnnouncementItem> announcements =
      <HomeAnnouncementItem>[
    HomeAnnouncementItem(
      id: 'preview-ann-1',
      teacherName: 'Ratna Pertiwi, M.T.',
      subjectName: 'Pemrograman Web',
      dateLabel: 'Hari ini • 08:15',
      content:
          'Silakan unduh modul praktikum pertemuan ke-6 pada tab Materi sebelum kelas dimulai ya.',
    ),
    HomeAnnouncementItem(
      id: 'preview-ann-2',
      teacherName: 'Hendra Wijaya, S.ST.',
      subjectName: 'Basis Data',
      dateLabel: 'Kemarin • 14:20',
      content:
          'Jangan lupa isi polling penentuan jadwal sesi review UTS di stream pengumuman kelas.',
    ),
  ];
}
