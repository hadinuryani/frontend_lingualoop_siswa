import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../data/grades_preview_data.dart';
import '../models/grade_models.dart';
import '../widgets/subject_grade_card.dart';

/// Fitur 5: Halaman Rekap Nilai Siswa terhubung ke `GET /student-portal/grades`.
class GradesScreen extends StatefulWidget {
  final bool showAppBar;

  const GradesScreen({super.key, this.showAppBar = true});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final StudentPortalService _service = StudentPortalService();
  String _searchQuery = '';
  String _filterMode = 'Semua'; // 'Semua' | 'Tuntas' | 'Perlu Perhatian'
  String? _expandedSubjectId;
  String _academicYear = '2026/2027';
  String _semester = 'Ganjil';
  int _kkm = 75;
  double? _apiOverallAverage;
  String? _apiPredicate;
  int? _apiPassedCount;
  double? _apiTugasOverall;
  double? _apiUtsOverall;
  List<SubjectGradeSummary> _grades = GradesPreviewData.subjects;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _academicYear = '-';
      _semester = '-';
      _grades = <SubjectGradeSummary>[];
      _loadGrades();
    }
  }

  Future<void> _loadGrades() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final StudentGradesData data = await _service.fetchGrades();
      if (!mounted) return;
      setState(() {
        _academicYear = data.academicYear;
        _semester = data.semester;
        _kkm = data.kkm;
        _apiOverallAverage = data.overallAverage;
        _apiPredicate = data.predicate;
        _apiPassedCount = data.passedCount;
        _apiTugasOverall = data.tugasOverall;
        _apiUtsOverall = data.utsOverall;
        _grades = data.subjects;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat rekap nilai.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _derivePredicate(double score) {
    if (score >= 90) return 'A';
    if (score >= 83) return 'B+';
    if (score >= 75) return 'B';
    if (score >= 65) return 'C+';
    if (score > 0) return 'C';
    return '-';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SubjectGradeSummary> get _filteredGrades {
    final String query = _searchQuery.trim().toLowerCase();
    return _grades.where((SubjectGradeSummary item) {
      final bool matchesSearch = query.isEmpty ||
          item.subjectName.toLowerCase().contains(query) ||
          item.teacherName.toLowerCase().contains(query) ||
          item.subjectCode.toLowerCase().contains(query);

      switch (_filterMode) {
        case 'Tuntas':
          return matchesSearch && item.isAboveKkm;
        case 'Perlu Perhatian':
          return matchesSearch && !item.isAboveKkm;
        default:
          return matchesSearch;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor =
        isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final double overallAverage = _apiOverallAverage ??
        (_grades.isEmpty
            ? 0
            : _grades.fold<double>(
                  0,
                  (double sum, SubjectGradeSummary g) => sum + g.averageScore,
                ) /
                _grades.length);
    final int passedCount = _apiPassedCount ??
        _grades.where((SubjectGradeSummary g) => g.isAboveKkm).length;
    final double tugasOverall = _apiTugasOverall ??
        (_grades.isEmpty
            ? 0
            : _grades.fold<double>(
                  0,
                  (double sum, SubjectGradeSummary g) => sum + g.tugasAvg,
                ) /
                _grades.length);
    final List<double> utsValues = _grades
        .where((SubjectGradeSummary g) => g.utsScore != null)
        .map((SubjectGradeSummary g) => g.utsScore!)
        .toList();
    final double utsOverall = _apiUtsOverall ??
        (utsValues.isEmpty
            ? 0
            : utsValues.reduce((double a, double b) => a + b) /
                utsValues.length);
    final String predicateLabel = (_apiPredicate != null &&
            _apiPredicate!.trim().isNotEmpty &&
            _apiPredicate!.trim() != '-')
        ? _apiPredicate!.trim()
        : _derivePredicate(overallAverage);

    final List<SubjectGradeSummary> filtered = _filteredGrades;

    final Widget content = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadGrades,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          widget.showAppBar ? 28 : 104,
        ),
        children: <Widget>[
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
              onRetry: _loadGrades,
            ),
            const SizedBox(height: 12),
          ],

          // 1. Header Kumulatif (clean neutral card identik dengan ScheduleBanner)
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        size: 22,
                        color: AppColors.primaryStrong,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Rata-rata Kumulatif',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryStrong,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: <Widget>[
                              Text(
                                overallAverage.toStringAsFixed(1),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (predicateLabel.isNotEmpty)
                                Text(
                                  '• Predikat $predicateLabel',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: mutedColor,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.reportCard),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.description_outlined,
                                size: 15,
                                color: AppColors.primaryStrong,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Lihat Rapor',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryStrong,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Semester $_semester $_academicYear',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$passedCount dari ${_grades.length} mapel tuntas KKM $_kkm',
                  style: TextStyle(fontSize: 12, color: mutedColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. Kartu Ringkasan 3 Metrik Netral
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: IntrinsicHeight(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _buildMetricCell(
                      label: 'Rata-rata Tugas',
                      value: tugasOverall.toStringAsFixed(1),
                      titleColor: titleColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                  VerticalDivider(width: 1, color: borderColor),
                  Expanded(
                    child: _buildMetricCell(
                      label: 'Rata-rata UTS',
                      value: utsOverall.toStringAsFixed(1),
                      titleColor: titleColor,
                      mutedColor: mutedColor,
                    ),
                  ),
                  VerticalDivider(width: 1, color: borderColor),
                  Expanded(
                    child: _buildMetricCell(
                      label: 'Mapel Tuntas',
                      value: '$passedCount/${_grades.length}',
                      titleColor: AppColors.primaryStrong,
                      mutedColor: mutedColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 3. Search Bar
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.search_rounded, size: 18, color: mutedColor),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (String val) =>
                        setState(() => _searchQuery = val),
                    style: TextStyle(fontSize: 13, color: titleColor),
                    decoration: InputDecoration(
                      hintText: 'Cari mata pelajaran atau guru...',
                      hintStyle: TextStyle(fontSize: 13, color: mutedColor),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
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
                    child: Icon(Icons.close_rounded, size: 16, color: mutedColor),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 4. Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <String>['Semua', 'Tuntas', 'Perlu Perhatian']
                  .map((String mode) {
                final bool isSelected = _filterMode == mode;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      mode == 'Semua' ? 'Semua (${_grades.length})' : mode,
                    ),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _filterMode = mode),
                    selectedColor: AppColors.primary,
                    backgroundColor: surfaceColor,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : borderColor,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : mutedColor,
                    ),
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // 5. Section Header
          Row(
            children: <Widget>[
              Text(
                'Nilai per Mata Pelajaran',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
              const Spacer(),
              Text(
                'KKM $_kkm',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          if (filtered.isEmpty)
            AppCard(
              padding: const EdgeInsets.all(28),
              child: Column(
                children: <Widget>[
                  Icon(Icons.search_off_rounded, size: 34, color: mutedColor),
                  const SizedBox(height: 8),
                  Text(
                    'Mata pelajaran tidak ditemukan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Coba kata kunci atau filter status lain.',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                ],
              ),
            )
          else
            ...filtered.map((SubjectGradeSummary subject) {
              final bool isExpanded = _expandedSubjectId == subject.subjectId;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SubjectGradeCard(
                  subject: subject,
                  isExpanded: isExpanded,
                  onToggle: () {
                    setState(() {
                      _expandedSubjectId =
                          isExpanded ? null : subject.subjectId;
                    });
                  },
                ),
              );
            }),
        ],
      ),
    );

    if (!widget.showAppBar) {
      return Container(color: canvasColor, child: content);
    }

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: titleColor),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Text(
          'Rekap Nilai',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
      ),
      body: content,
    );
  }

  Widget _buildMetricCell({
    required String label,
    required String value,
    required Color titleColor,
    required Color mutedColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: mutedColor,
            ),
          ),
        ],
      ),
    );
  }
}
