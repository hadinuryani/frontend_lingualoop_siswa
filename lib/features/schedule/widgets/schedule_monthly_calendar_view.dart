import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../models/schedule_models.dart';

enum _DateStatusType { empty, weekend, holiday, schedule }

class _DateStatus {
  final _DateStatusType type;
  final String label;
  final List<ScheduleSlot> slots;

  const _DateStatus({
    required this.type,
    this.label = '',
    this.slots = const [],
  });
}

/// Tampilan tab "Kalender Bulanan" + Agenda Detail Tanggal Terpilih
/// (mengikuti desain Dribbble-clean pada `Teacher/Schedule/index.jsx`).
class ScheduleMonthlyCalendarView extends StatelessWidget {
  final DateTime currentMonth;
  final DateTime selectedDate;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;
  final Map<String, List<ScheduleSlot>> weeklySchedule;

  const ScheduleMonthlyCalendarView({
    super.key,
    required this.currentMonth,
    required this.selectedDate,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectDate,
    required this.weeklySchedule,
  });

  static const List<String> _monthNames = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];

  static const List<String> _dayNamesFull = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];

  String _dayNameID(DateTime date) => _dayNamesFull[date.weekday - 1];

  String _formatMonthYear(DateTime date) => '${_monthNames[date.month - 1]} ${date.year}';

  String _formatFullDate(DateTime date) =>
      '${_dayNameID(date)}, ${date.day} ${_monthNames[date.month - 1]}';

  _DateStatus _getDateStatus(DateTime date) {
    if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
      return const _DateStatus(type: _DateStatusType.weekend, label: 'Libur Akhir Pekan');
    }

    final holidayName = ScheduleHolidays.byDate[ScheduleHolidays.formatKey(date)];
    if (holidayName != null) {
      return _DateStatus(type: _DateStatusType.holiday, label: holidayName);
    }

    final daySlots = weeklySchedule[_dayNameID(date)] ?? [];
    if (daySlots.isNotEmpty) {
      return _DateStatus(
        type: _DateStatusType.schedule,
        label: 'Ada Jadwal Pelajaran',
        slots: daySlots,
      );
    }

    return const _DateStatus(type: _DateStatusType.empty, label: 'Tidak ada jadwal');
  }

  List<DateTime?> _buildCalendarCells() {
    final firstDay = DateTime(currentMonth.year, currentMonth.month, 1);
    final daysInMonth = DateTime(currentMonth.year, currentMonth.month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1; // Monday = 0 .. Sunday = 6

    final cells = <DateTime?>[];
    for (int i = 0; i < leadingEmpty; i++) {
      cells.add(null);
    }
    for (int day = 1; day <= daysInMonth; day++) {
      cells.add(DateTime(currentMonth.year, currentMonth.month, day));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final surfaceBg = isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final titleColor = isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final mutedColor = isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final now = DateTime.now();
    final cells = _buildCalendarCells();
    final selectedStatus = _getDateStatus(selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card Kalender Bulanan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Bulan & Pill Navigasi (< • >)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text(
                            'KALENDER JADWAL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.9,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatMonthYear(currentMonth),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: surfaceBg,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MonthNavButton(icon: Icons.chevron_left_rounded, onTap: onPrevMonth),
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mutedColor.withValues(alpha: 0.4),
                          ),
                        ),
                        _MonthNavButton(icon: Icons.chevron_right_rounded, onTap: onNextMonth),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Header Hari (SEN - MIN)
              Row(
                children: _dayNamesFull.map((d) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        d.substring(0, 3).toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: mutedColor,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),

              // Grid Tanggal 7 Kolom
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                  childAspectRatio: 0.82,
                ),
                itemCount: cells.length,
                itemBuilder: (context, idx) {
                  final date = cells[idx];
                  if (date == null) return const SizedBox.shrink();

                  final status = _getDateStatus(date);
                  final isSelected = date.year == selectedDate.year &&
                      date.month == selectedDate.month &&
                      date.day == selectedDate.day;
                  final isToday = date.year == now.year &&
                      date.month == now.month &&
                      date.day == now.day;

                  Color cellBg = Colors.transparent;
                  Color cellBorder = Colors.transparent;
                  Color textColor = titleColor;

                  if (status.type == _DateStatusType.holiday) {
                    cellBg = AppColors.danger.withValues(alpha: isDark ? 0.10 : 0.06);
                    cellBorder = AppColors.danger.withValues(alpha: 0.25);
                    textColor = AppColors.danger;
                  } else if (status.type == _DateStatusType.weekend) {
                    textColor = mutedColor.withValues(alpha: 0.7);
                  }

                  if (isToday && !isSelected) {
                    cellBorder = AppColors.primary.withValues(alpha: 0.45);
                    textColor = AppColors.primary;
                  }

                  if (isSelected) {
                    cellBg = AppColors.primary;
                    cellBorder = AppColors.primary;
                    textColor = Colors.white;
                  }

                  return Material(
                    color: cellBg,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => onSelectDate(date),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: cellBorder,
                            width: isToday && !isSelected ? 1.5 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${date.day}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                              ),
                            ),
                            if (status.type == _DateStatusType.schedule)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.22)
                                      : AppColors.primary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${status.slots.length}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected ? Colors.white : AppColors.primary,
                                  ),
                                ),
                              )
                            else if (status.type == _DateStatusType.holiday)
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? Colors.white : AppColors.danger,
                                ),
                              )
                            else
                              const SizedBox(height: 6),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),
              Divider(height: 1, color: borderColor),
              const SizedBox(height: 12),

              // Legend
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _LegendChip(
                    dot: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.2),
                        border: Border.all(color: AppColors.primary),
                      ),
                    ),
                    label: 'Ada Kelas',
                    surfaceBg: surfaceBg,
                    borderColor: borderColor,
                    textColor: mutedColor,
                  ),
                  _LegendChip(
                    dot: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.danger,
                      ),
                    ),
                    label: 'Hari Libur',
                    surfaceBg: surfaceBg,
                    borderColor: borderColor,
                    textColor: mutedColor,
                  ),
                  _LegendChip(
                    dot: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                    ),
                    label: 'Hari Ini',
                    surfaceBg: surfaceBg,
                    borderColor: borderColor,
                    textColor: mutedColor,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Agenda Detail Box untuk Tanggal Terpilih (padanan kolom kanan di React)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AGENDA: ${_formatFullDate(selectedDate).toUpperCase()}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: mutedColor,
                ),
              ),
              const SizedBox(height: 14),
              if (selectedStatus.type == _DateStatusType.holiday)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.coffee_rounded, size: 30, color: AppColors.danger),
                      const SizedBox(height: 8),
                      const Text(
                        'Hari Libur Resmi',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.danger,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedStatus.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                )
              else if (selectedStatus.type == _DateStatusType.weekend)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: surfaceBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.coffee_rounded, size: 30, color: mutedColor),
                      const SizedBox(height: 8),
                      Text(
                        'Libur Akhir Pekan',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Waktu untuk istirahat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                )
              else if (selectedStatus.type == _DateStatusType.schedule)
                Column(
                  children: selectedStatus.slots.map((slot) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: surfaceBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.schedule_rounded, size: 13, color: mutedColor),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    'Sesi ${slot.period}  •  ${slot.timeRange}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: mutedColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  slot.room,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: titleColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              slot.subject,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              slot.teacherName,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                )
              else
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Tidak ada jadwal pelajaran di tanggal ini.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MonthNavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.darkCard : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 16,
            color: isDark ? AppColors.darkBodyText : AppColors.lightBodyText,
          ),
        ),
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  final Widget dot;
  final String label;
  final Color surfaceBg;
  final Color borderColor;
  final Color textColor;

  const _LegendChip({
    required this.dot,
    required this.label,
    required this.surfaceBg,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          dot,
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
