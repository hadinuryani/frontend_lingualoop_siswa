import '../models/schedule_models.dart';

/// Data fallback jadwal mingguan untuk mode preview / test.
class SchedulePreviewData {
  SchedulePreviewData._();

  static const Map<String, List<ScheduleSlot>> weeklySchedule =
      <String, List<ScheduleSlot>>{
    'Senin': <ScheduleSlot>[
      ScheduleSlot(
        period: 1,
        timeRange: '07:00 - 08:30',
        subject: 'Pemrograman Web & Perangkat Bergerak',
        teacherName: 'Ratna Pertiwi, M.T.',
        room: 'Lab RPL 1',
        isOngoing: true,
      ),
      ScheduleSlot(
        period: 2,
        timeRange: '08:30 - 10:00',
        subject: 'Basis Data',
        teacherName: 'Hendra Wijaya, S.ST.',
        room: 'R. 204',
      ),
      ScheduleSlot(
        period: 3,
        timeRange: '10:15 - 11:45',
        subject: 'Bahasa Inggris',
        teacherName: 'Siti Aminah, S.Pd.',
        room: 'R. 102',
      ),
    ],
    'Selasa': <ScheduleSlot>[
      ScheduleSlot(
        period: 1,
        timeRange: '07:00 - 08:30',
        subject: 'Pemrograman Berorientasi Objek',
        teacherName: 'Budi Santoso, S.Kom.',
        room: 'Lab RPL 2',
      ),
      ScheduleSlot(
        period: 2,
        timeRange: '08:30 - 10:00',
        subject: 'Matematika',
        teacherName: 'Ahmad Dahlan, S.Pd.',
        room: 'R. 105',
      ),
    ],
    'Rabu': <ScheduleSlot>[
      ScheduleSlot(
        period: 1,
        timeRange: '07:00 - 08:30',
        subject: 'Produk Kreatif & Kewirausahaan',
        teacherName: 'Dewi Lestari, S.E.',
        room: 'R. 201',
      ),
      ScheduleSlot(
        period: 2,
        timeRange: '08:30 - 10:00',
        subject: 'Pemrograman Web & Perangkat Bergerak',
        teacherName: 'Ratna Pertiwi, M.T.',
        room: 'Lab RPL 1',
      ),
    ],
    'Kamis': <ScheduleSlot>[
      ScheduleSlot(
        period: 1,
        timeRange: '07:00 - 08:30',
        subject: 'Basis Data',
        teacherName: 'Hendra Wijaya, S.ST.',
        room: 'Lab Basis Data',
      ),
      ScheduleSlot(
        period: 2,
        timeRange: '08:30 - 10:00',
        subject: 'Bahasa Indonesia',
        teacherName: 'Rina Marlina, M.Pd.',
        room: 'R. 103',
      ),
    ],
    'Jumat': <ScheduleSlot>[
      ScheduleSlot(
        period: 1,
        timeRange: '07:30 - 09:00',
        subject: 'Pendidikan Agama & Budi Pekerti',
        teacherName: 'Ust. Fajar Nugroho, S.Ag.',
        room: 'R. 101',
      ),
      ScheduleSlot(
        period: 2,
        timeRange: '09:15 - 10:45',
        subject: 'Pemrograman Berorientasi Objek',
        teacherName: 'Budi Santoso, S.Kom.',
        room: 'Lab RPL 2',
      ),
    ],
  };
}
