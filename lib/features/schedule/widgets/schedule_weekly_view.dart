import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_card.dart';
import '../models/schedule_models.dart';

/// Tampilan tab "Jadwal Mingguan" versi mobile dengan proporsi kartu bersih
/// dan penempatan informasi sesi & jam yang sejajar di bagian atas kartu.
class ScheduleWeeklyView extends StatelessWidget {
  final List<String> days;
  final String selectedDay;
  final ValueChanged<String> onSelectDay;
  final Map<String, List<ScheduleSlot>> weeklySchedule;

  const ScheduleWeeklyView({
    super.key,
    required this.days,
    required this.selectedDay,
    required this.onSelectDay,
    required this.weeklySchedule,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color surfaceBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final Color mutedSurface =
        isDark ? AppColors.darkSurface : AppColors.lightSurfaceMuted;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final List<ScheduleSlot> slots =
        weeklySchedule[selectedDay] ?? <ScheduleSlot>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Selector Hari 5 Kolom Seimbang (Senin - Jumat)
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: mutedSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: days.map((String day) {
              final bool isSelected = day == selectedDay;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelectDay(day),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected ? surfaceBg : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: isSelected
                          ? <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.18 : 0.05,
                                ),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      day,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        color:
                            isSelected ? AppColors.primaryStrong : mutedColor,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Subheader Hari + Jumlah Sesi
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              'Jadwal Hari $selectedDay',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            Text(
              '${slots.length} sesi pelajaran',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: mutedColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        if (slots.isEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Column(
              children: <Widget>[
                Icon(Icons.event_busy_rounded, size: 34, color: mutedColor),
                const SizedBox(height: 10),
                Text(
                  'Tidak ada jadwal pelajaran di hari $selectedDay',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: mutedColor,
                  ),
                ),
              ],
            ),
          )
        else
          ...slots.map((ScheduleSlot slot) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(15),
                borderColor: slot.isOngoing ? AppColors.primary : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Baris Atas: Sesi & Jam (kiri) + Status Berlangsung (kanan)
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: slot.isOngoing
                              ? AppColors.primaryStrong
                              : mutedColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Sesi ${slot.period}  •  ${slot.timeRange}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: slot.isOngoing
                                  ? AppColors.primaryStrong
                                  : mutedColor,
                            ),
                          ),
                        ),
                        if (slot.isOngoing) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryStrong,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Berlangsung',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryStrong,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Tengah: Nama Mata Pelajaran (penuh, leluasa terbaca)
                    Text(
                      slot.subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: borderColor),
                    const SizedBox(height: 10),

                    // Baris Bawah: Guru (kiri) & Ruang Kelas (kanan)
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: mutedColor,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            slot.teacherName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: mutedColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.meeting_room_outlined,
                          size: 14,
                          color: mutedColor,
                        ),
                        const SizedBox(width: 4),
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
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
