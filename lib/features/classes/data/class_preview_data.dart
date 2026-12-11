import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../models/class_models.dart';

/// Data fallback preview untuk daftar kelas dan detail kelas saat mode offline/preview.
class ClassPreviewData {
  ClassPreviewData._();

  static const List<StudentClassItem> classes = <StudentClassItem>[
    StudentClassItem(
      id: 'cls-web',
      subjectName: 'Pemrograman Web & Perangkat Bergerak',
      subjectCode: 'RPL-202',
      teacherName: 'Ratna Pertiwi, M.T.',
      major: 'RPL',
      scheduleDay: 'Senin',
      scheduleTime: '07:00 WIB',
      room: 'Lab RPL 1',
      pendingTasksCount: 1,
      accentColor: AppColors.warning,
      icon: Icons.code_rounded,
    ),
    StudentClassItem(
      id: 'cls-db',
      subjectName: 'Basis Data & Manajemen Database',
      subjectCode: 'RPL-203',
      teacherName: 'Hendra Wijaya, S.ST.',
      major: 'RPL',
      scheduleDay: 'Senin',
      scheduleTime: '08:30 WIB',
      room: 'R. 204',
      pendingTasksCount: 1,
      accentColor: AppColors.primary,
      icon: Icons.storage_rounded,
    ),
    StudentClassItem(
      id: 'cls-pbo',
      subjectName: 'Pemrograman Berorientasi Objek (PBO)',
      subjectCode: 'RPL-201',
      teacherName: 'Budi Santoso, S.Kom.',
      major: 'RPL',
      scheduleDay: 'Selasa',
      scheduleTime: '07:00 WIB',
      room: 'Lab RPL 2',
      pendingTasksCount: 0,
      accentColor: AppColors.info,
      icon: Icons.terminal_rounded,
    ),
    StudentClassItem(
      id: 'cls-eng',
      subjectName: 'Bahasa Inggris',
      subjectCode: 'UMM-104',
      teacherName: 'Siti Aminah, S.Pd.',
      major: 'Umum',
      scheduleDay: 'Senin',
      scheduleTime: '10:15 WIB',
      room: 'R. 102',
      pendingTasksCount: 0,
      accentColor: AppColors.success,
      icon: Icons.translate_rounded,
    ),
    StudentClassItem(
      id: 'cls-math',
      subjectName: 'Matematika Terapan',
      subjectCode: 'UMM-102',
      teacherName: 'Ahmad Dahlan, S.Pd.',
      major: 'Umum',
      scheduleDay: 'Selasa',
      scheduleTime: '08:30 WIB',
      room: 'R. 105',
      pendingTasksCount: 0,
      accentColor: AppColors.danger,
      icon: Icons.calculate_outlined,
    ),
  ];

  static StudentClassItem get fallbackClass => classes.first;

  static List<ClassAnnouncementItem> announcementsFor(StudentClassItem cls) {
    return <ClassAnnouncementItem>[
      ClassAnnouncementItem(
        id: 'ann-1-${cls.id}',
        pollId: 'poll-1-${cls.id}',
        authorName: cls.teacherName,
        date: 'Hari ini • 07:30',
        content:
            'Selamat datang di kelas ${cls.subjectName}. Silakan pelajari modul Bab 1 dan isi polling jadwal review materi sebelum kuis dimulai.',
        attachments: const <ClassAttachment>[
          ClassAttachment(
            type: 'pdf',
            name: 'Silabus_Semester_Genap.pdf',
            sizeOrUrl: '1.2 MB',
          ),
        ],
        pollQuestion: 'Jadwal review tambahan sebelum kuis?',
        pollOptions: const <ClassPollOption>[
          ClassPollOption(id: 'opt-1', text: 'Rabu sore (15:30)', votes: 14),
          ClassPollOption(id: 'opt-2', text: 'Kamis istirahat ke-2', votes: 9),
          ClassPollOption(id: 'opt-3', text: 'Review mandiri via modul', votes: 5),
        ],
        comments: const <ClassCommentItem>[
          ClassCommentItem(
            authorName: 'Nadia Kusuma',
            date: '07:45',
            content: 'Baik Bu, materi modul sudah bisa diunduh.',
          ),
        ],
      ),
      ClassAnnouncementItem(
        id: 'ann-2-${cls.id}',
        authorName: cls.teacherName,
        date: '2 hari lalu',
        content:
            'Jangan lupa membawa catatan praktikum pada pertemuan berikutnya serta memastikan kehadiran tercatat melalui scan QR di kelas.',
        attachments: const <ClassAttachment>[
          ClassAttachment(
            type: 'link',
            name: 'Referensi Dokumentasi Resmi',
            sizeOrUrl: 'docs.lingualoop.sch.id',
          ),
        ],
      ),
    ];
  }

  static List<ClassMaterialItem> materialsFor(StudentClassItem cls) {
    return <ClassMaterialItem>[
      ClassMaterialItem(
        id: 'mat-1-${cls.id}',
        topic: 'Bab 1: Konsep Dasar & Arsitektur',
        title: 'Pengenalan ${cls.subjectName}',
        description:
            'Ringkasan materi inti pertemuan 1-2 beserta contoh studi kasus terstruktur.',
        authorName: cls.teacherName,
        date: '10 Okt 2026',
        attachments: const <ClassAttachment>[
          ClassAttachment(
            type: 'pdf',
            name: 'Modul_Bab_1.pdf',
            sizeOrUrl: '2.4 MB',
          ),
          ClassAttachment(
            type: 'ppt',
            name: 'Slide_Pertemuan_1.pptx',
            sizeOrUrl: '4.1 MB',
          ),
        ],
      ),
      ClassMaterialItem(
        id: 'mat-2-${cls.id}',
        topic: 'Bab 2: Implementasi & Studi Kasus',
        title: 'Panduan Praktikum Mandiri',
        description:
            'Langkah pengerjaan proyek mini dan rubrik penilaian keterampilan.',
        authorName: cls.teacherName,
        date: '14 Okt 2026',
        attachments: const <ClassAttachment>[
          ClassAttachment(
            type: 'link',
            name: 'Video Pembahasan Kelas',
            sizeOrUrl: 'stream.lingualoop.sch.id',
          ),
        ],
      ),
    ];
  }

  static const List<ClassAssignmentItem> assignments = <ClassAssignmentItem>[
    ClassAssignmentItem(
      id: 'asg-quiz-1',
      title: 'Kuis Pemahaman Konsep Bab 1',
      typeLabel: 'QUIZ',
      questionTypeLabel: 'Pilihan Ganda',
      status: 'active',
      deadlineText: 'Besok, 23:59',
      durationMinutes: 30,
      totalQuestions: 10,
    ),
    ClassAssignmentItem(
      id: 'asg-lat-2',
      title: 'Latihan 3: Analisis & Upload Laporan',
      typeLabel: 'LATIHAN',
      questionTypeLabel: 'Essay & Upload',
      status: 'active',
      deadlineText: 'Sabtu, 23:59',
      durationMinutes: 45,
      totalQuestions: 4,
    ),
    ClassAssignmentItem(
      id: 'asg-eval-0',
      title: 'Tugas Evaluasi Diagnostik Awal',
      typeLabel: 'TUGAS',
      questionTypeLabel: 'Essay & Upload',
      status: 'graded',
      deadlineText: 'Selesai',
      durationMinutes: 30,
      totalQuestions: 5,
      score: 92,
    ),
  ];

  static const List<ClassMeetingAttendanceItem> attendanceMeetings =
      <ClassMeetingAttendanceItem>[
    ClassMeetingAttendanceItem(
      meetingNumber: 4,
      title: 'Praktikum Integrasi & Pengujian',
      dateText: '14 Okt 2026',
      timeText: '07:08 WIB',
      status: 'H',
    ),
    ClassMeetingAttendanceItem(
      meetingNumber: 3,
      title: 'Implementasi Fitur Inti',
      dateText: '09 Okt 2026',
      timeText: '-',
      status: 'I',
    ),
    ClassMeetingAttendanceItem(
      meetingNumber: 2,
      title: 'Pendalaman Struktur & Studi Kasus',
      dateText: '07 Okt 2026',
      timeText: '07:03 WIB',
      status: 'H',
    ),
    ClassMeetingAttendanceItem(
      meetingNumber: 1,
      title: 'Kontrak Belajar & Pengantar Modul',
      dateText: '02 Okt 2026',
      timeText: '07:01 WIB',
      status: 'H',
    ),
  ];
}
