import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/responsive.dart';
import '../../../routes/app_routes.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../../grades/models/grade_models.dart';
import '../data/class_preview_data.dart';
import '../models/class_models.dart';

/// Fitur 4: Halaman Kelas Saya identik dengan `Student/Classes/index.jsx` di web React.
class ClassesScreen extends StatefulWidget {
  final bool showAppBar;

  const ClassesScreen({super.key, this.showAppBar = true});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final StudentPortalService _service = StudentPortalService();
  String _searchQuery = '';
  String _className = 'XI RPL 1';
  List<StudentClassItem> _classes = ClassPreviewData.classes;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _className = '-';
      _classes = <StudentClassItem>[];
      _loadClasses();
    }
  }

  Future<void> _loadClasses() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final Future<StudentClassesData> classesFuture = _service.fetchClasses();
      final Future<StudentGradesData?> gradesFuture = _service
          .fetchGrades()
          .then<StudentGradesData?>((StudentGradesData g) => g)
          .catchError((_) => null);

      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        classesFuture,
        gradesFuture,
      ]);
      if (!mounted) return;
      final StudentClassesData data = results[0] as StudentClassesData;
      final StudentGradesData? grades = results[1] as StudentGradesData?;

      final Map<String, SubjectGradeSummary> gradeBySubject =
          <String, SubjectGradeSummary>{};
      if (grades != null) {
        for (final SubjectGradeSummary g in grades.subjects) {
          gradeBySubject[g.subjectId] = g;
        }
      }

      final List<StudentClassItem> enriched = data.items.map((StudentClassItem c) {
        final SubjectGradeSummary? g = gradeBySubject[c.subjectId];
        final double? avg =
            (g != null && g.assessments.isNotEmpty) ? g.averageScore : null;
        return StudentClassItem(
          id: c.id,
          classId: c.classId,
          subjectId: c.subjectId,
          subjectName: c.subjectName,
          subjectCode: c.subjectCode,
          teacherName: c.teacherName,
          teacherPhoto: c.teacherPhoto,
          teacherEmail: c.teacherEmail,
          teacherPhone: c.teacherPhone,
          teacherNip: c.teacherNip,
          homeroomTeacher: c.homeroomTeacher,
          major: c.major,
          scheduleDay: c.scheduleDay,
          scheduleTime: c.scheduleTime,
          room: c.room,
          pendingTasksCount: c.pendingTasksCount,
          averageScore: avg,
          kkm: g?.kkm ?? grades?.kkm ?? 75,
          accentColor: c.accentColor,
          icon: c.icon,
        );
      }).toList();

      setState(() {
        _className = data.className;
        _classes = enriched;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat daftar kelas.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StudentClassItem> get _filteredClasses {
    final String q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _classes;
    return _classes.where((StudentClassItem item) {
      return item.subjectName.toLowerCase().contains(q) ||
          item.teacherName.toLowerCase().contains(q) ||
          item.subjectCode.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final List<StudentClassItem> filtered = _filteredClasses;
    final int columns = AppResponsive.gridColumns(context);

    final Widget bodyContent = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadClasses,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppResponsive.pagePadding(context),
        children: <Widget>[
          AppResponsive.constrain(
            maxWidth: 1120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Kelas Saya',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _className == '-'
                      ? '${_classes.length} mata pelajaran'
                      : 'Kelas $_className · ${_classes.length} mata pelajaran',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 14),

                // Search bar identik React (`max-w-md`)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    height: 46,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: mutedColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (String val) =>
                                setState(() => _searchQuery = val),
                            style: TextStyle(fontSize: 13, color: titleColor),
                            decoration: InputDecoration(
                              hintText: 'Cari nama mapel atau guru pengampu...',
                              hintStyle:
                                  TextStyle(fontSize: 13, color: mutedColor),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: mutedColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (_isLoading) ...<Widget>[
                  const LinearProgressIndicator(
                    minHeight: 2.5,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 12),
                ],
                if (_errorMessage != null) ...<Widget>[
                  AppErrorBanner(
                    message: _errorMessage!,
                    onRetry: _loadClasses,
                  ),
                  const SizedBox(height: 14),
                ],

                if (filtered.isEmpty)
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: 36,
                      horizontal: 20,
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Kelas tidak ditemukan'
                              : 'Belum terdaftar di kelas',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'Tidak ada mapel atau guru yang cocok dengan "$_searchQuery".'
                              : 'Hubungi admin sekolah jika kelas atau mata pelajaranmu belum muncul.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  )
                else
                  _buildClassGrid(
                    items: filtered,
                    columns: columns,
                    titleColor: titleColor,
                    mutedColor: mutedColor,
                    borderColor: borderColor,
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    if (!widget.showAppBar) return bodyContent;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightCanvas,
      appBar: AppBar(title: const Text('Kelas Saya')),
      body: bodyContent,
    );
  }

  Widget _buildClassGrid({
    required List<StudentClassItem> items,
    required int columns,
    required Color titleColor,
    required Color mutedColor,
    required Color borderColor,
  }) {
    if (columns <= 1) {
      return Column(
        children: items
            .map(
              (StudentClassItem cls) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildClassCard(
                  cls: cls,
                  titleColor: titleColor,
                  mutedColor: mutedColor,
                  borderColor: borderColor,
                ),
              ),
            )
            .toList(),
      );
    }

    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < items.length; i += columns) {
      final List<Widget> rowChildren = <Widget>[];
      for (int c = 0; c < columns; c++) {
        if (c > 0) rowChildren.add(const SizedBox(width: 14));
        if (i + c < items.length) {
          rowChildren.add(
            Expanded(
              child: _buildClassCard(
                cls: items[i + c],
                titleColor: titleColor,
                mutedColor: mutedColor,
                borderColor: borderColor,
              ),
            ),
          );
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rowChildren,
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildClassCard({
    required StudentClassItem cls,
    required Color titleColor,
    required Color mutedColor,
    required Color borderColor,
  }) {
    final String avgLabel =
        cls.averageScore == null ? '–' : cls.averageScore!.toStringAsFixed(1);
    return AppCard(
      padding: const EdgeInsets.all(18),
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.classDetail,
        arguments: cls,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  AppHelpers.subjectMonogram(cls.subjectCode),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryStrong,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      cls.subjectName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cls.teacherName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (cls.pendingTasksCount > 0) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${cls.pendingTasksCount} tugas',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Icon(
                Icons.access_time_rounded,
                size: 14,
                color: mutedColor,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  '${cls.scheduleDay} ${cls.scheduleTime}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: mutedColor,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('|', style: TextStyle(color: borderColor)),
              ),
              const Icon(
                Icons.emoji_events_outlined,
                size: 14,
                color: AppColors.secondary,
              ),
              const SizedBox(width: 4),
              Text('Nilai ', style: TextStyle(fontSize: 12, color: mutedColor)),
              Text(
                avgLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: borderColor),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Buka kelas',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: mutedColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
