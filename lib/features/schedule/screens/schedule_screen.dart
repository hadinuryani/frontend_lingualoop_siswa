import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_error_banner.dart';
import '../data/schedule_preview_data.dart';
import '../models/schedule_models.dart';
import '../widgets/schedule_banner.dart';
import '../widgets/schedule_monthly_calendar_view.dart';
import '../widgets/schedule_weekly_view.dart';

/// Fitur 3: Halaman Jadwal Pelajaran Mingguan & Kalender Bulanan Siswa
/// terhubung ke `GET /student-portal/schedules`.
class ScheduleScreen extends StatefulWidget {
  final bool showAppBar;

  const ScheduleScreen({super.key, this.showAppBar = true});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static const List<String> _days = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
  ];
  final StudentPortalService _service = StudentPortalService();

  String _activeView = 'weekly';
  late String _selectedDay;
  late DateTime _currentMonth;
  late DateTime _selectedDate;
  String _academicYear = '2026/2027';
  String _className = 'XI RPL 1';
  Map<String, List<ScheduleSlot>> _weeklySchedule =
      SchedulePreviewData.weeklySchedule;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final DateTime now = AppSessionStore.instance.serverNow;
    _currentMonth = DateTime(now.year, now.month, 1);
    _selectedDate = now;
    _selectedDay =
        now.weekday <= DateTime.friday ? _days[now.weekday - 1] : 'Senin';
    if (ApiClient.instance.isAuthenticated) {
      _academicYear = '-';
      _className = '-';
      _weeklySchedule = <String, List<ScheduleSlot>>{};
      _loadSchedules();
    }
  }

  Future<void> _loadSchedules() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final StudentScheduleData data = await _service.fetchSchedules();
      if (!mounted) return;
      final DateTime now = data.serverTime ?? AppSessionStore.instance.serverNow;
      setState(() {
        _className = data.className;
        _academicYear = data.academicYear;
        _currentMonth = DateTime(now.year, now.month, 1);
        _selectedDate = now;
        if (_days.contains(data.todayDay)) {
          _selectedDay = data.todayDay;
        }
        _weeklySchedule = data.weeklySchedule;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat jadwal pelajaran.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    final Widget bodyContent = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadSchedules,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppResponsive.centeredPagePadding(context, maxWidth: 920),
        children: <Widget>[
          ScheduleBanner(
            academicYear: _academicYear,
            className: _className,
          ),
          if (_isLoading) ...<Widget>[
            const SizedBox(height: 10),
            const LinearProgressIndicator(
              minHeight: 2.5,
              color: AppColors.primary,
            ),
          ],
          if (_errorMessage != null) ...<Widget>[
            const SizedBox(height: 12),
            AppErrorBanner(
              message: _errorMessage!,
              onRetry: _loadSchedules,
            ),
          ],
          const SizedBox(height: 18),
          Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor, width: 1)),
            ),
            child: Row(
              children: <Widget>[
                _ScheduleTabButton(
                  label: 'Jadwal Mingguan',
                  isActive: _activeView == 'weekly',
                  mutedColor: mutedColor,
                  onTap: () => setState(() => _activeView = 'weekly'),
                ),
                _ScheduleTabButton(
                  label: 'Kalender Bulanan',
                  isActive: _activeView == 'calendar',
                  mutedColor: mutedColor,
                  onTap: () => setState(() => _activeView = 'calendar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_activeView == 'weekly')
            ScheduleWeeklyView(
              days: _days,
              selectedDay: _selectedDay,
              onSelectDay: (String day) => setState(() => _selectedDay = day),
              weeklySchedule: _weeklySchedule,
            )
          else
            ScheduleMonthlyCalendarView(
              currentMonth: _currentMonth,
              selectedDate: _selectedDate,
              onPrevMonth: () => setState(() {
                _currentMonth =
                    DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
              }),
              onNextMonth: () => setState(() {
                _currentMonth =
                    DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
              }),
              onSelectDate: (DateTime date) =>
                  setState(() => _selectedDate = date),
              weeklySchedule: _weeklySchedule,
            ),
        ],
      ),
    );

    if (!widget.showAppBar) return bodyContent;

    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Pelajaran')),
      body: bodyContent,
    );
  }
}

class _ScheduleTabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color mutedColor;
  final VoidCallback onTap;

  const _ScheduleTabButton({
    required this.label,
    required this.isActive,
    required this.mutedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive ? AppColors.primary : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isActive ? AppColors.primaryStrong : mutedColor,
            ),
          ),
        ),
      ),
    );
  }
}
