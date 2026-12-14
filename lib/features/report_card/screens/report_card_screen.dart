import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';

/// Fitur 7: Halaman Catatan Wali Kelas & Rapor Digital Semester
/// terhubung ke `GET /api/v1/student-portal/report-card`.
class ReportCardScreen extends StatefulWidget {
  const ReportCardScreen({super.key});

  @override
  State<ReportCardScreen> createState() => _ReportCardScreenState();
}

class _ReportCardScreenState extends State<ReportCardScreen> {
  final StudentPortalService _service = StudentPortalService();
  bool _isLoading = false;
  String? _errorMessage;

  StudentReportCardData _report = const StudentReportCardData(
    studentName: 'Siswa LinguaLoop',
    nis: 'S-20001',
    className: 'XI IPA 1',
    majorName: 'IPA',
    academicYear: '2026/2027',
    semester: 'Ganjil',
    homeroomTeacher: 'Guru LinguaLoop',
    homeroomNote:
        'Menunjukkan perkembangan yang sangat baik dalam diskusi kelas dan praktikum laboratorium.',
    overallAverage: 86.4,
    overallGrade: 'B+',
    hadirCount: 42,
    izinCount: 2,
    sakitCount: 1,
    alphaCount: 1,
    subjects: <ReportCardSubjectData>[
      ReportCardSubjectData(
        subjectCode: 'BIO-11',
        subjectName: 'Biologi',
        kkm: 75,
        finalScore: 89.5,
        predicate: 'B+',
        isPassing: true,
        description: 'Tuntas melampaui KKM dengan penguasaan konsep sel yang baik.',
      ),
      ReportCardSubjectData(
        subjectCode: 'RPL-202',
        subjectName: 'Pemrograman Web & Perangkat Bergerak',
        kkm: 75,
        finalScore: 91.5,
        predicate: 'A',
        isPassing: true,
        description: 'Sangat baik dalam merancang antarmuka dan integrasi API.',
      ),
      ReportCardSubjectData(
        subjectCode: 'UMM-102',
        subjectName: 'Matematika Terapan',
        kkm: 75,
        finalScore: 72.0,
        predicate: 'C+',
        isPassing: false,
        description: 'Perlu pendalaman latihan pada materi matriks dan vektor.',
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _report = const StudentReportCardData(
        studentName: '-',
        nis: '-',
        className: '-',
        majorName: '-',
        academicYear: '-',
        semester: '-',
        homeroomTeacher: '-',
        homeroomNote: '',
        overallAverage: 0,
        overallGrade: '-',
        hadirCount: 0,
        izinCount: 0,
        sakitCount: 0,
        alphaCount: 0,
        subjects: <ReportCardSubjectData>[],
      );
      _loadReportCard();
    }
  }

  Future<void> _loadReportCard() async {
    if (!ApiClient.instance.isAuthenticated) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final StudentReportCardData data = await _service.fetchReportCard();
      if (!mounted) return;
      setState(() => _report = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal memuat data rapor siswa.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor =
        isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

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
          'Rapor & Catatan Wali Kelas',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: borderColor),
        ),
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadReportCard,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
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
                onRetry: _loadReportCard,
              ),
              const SizedBox(height: 12),
            ],
            // 1. Kartu Identitas & Nilai Akhir
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.description_outlined,
                      size: 22,
                      color: AppColors.primaryStrong,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _report.studentName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'NIS ${_report.nis} • Kelas ${_report.className}',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Semester ${_report.semester} ${_report.academicYear}',
                          style: TextStyle(fontSize: 12, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Text(
                        _report.overallAverage.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryStrong,
                        ),
                      ),
                      Text(
                        'Predikat ${_report.overallGrade}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 2. Catatan Pembinaan Wali Kelas
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Catatan Wali Kelas',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _report.homeroomTeacher,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryStrong,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _report.homeroomNote,
                    style: TextStyle(
                      fontSize: 13,
                      color: titleColor.withValues(alpha: 0.9),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Rekap Ketidakhadiran Semester
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              child: IntrinsicHeight(
                child: Row(
                  children: <Widget>[
                    _attStat(
                      'Hadir',
                      '${_report.hadirCount}',
                      AppColors.primaryStrong,
                      mutedColor,
                    ),
                    VerticalDivider(width: 1, color: borderColor),
                    _attStat(
                      'Izin',
                      '${_report.izinCount}',
                      titleColor,
                      mutedColor,
                    ),
                    VerticalDivider(width: 1, color: borderColor),
                    _attStat(
                      'Sakit',
                      '${_report.sakitCount}',
                      titleColor,
                      mutedColor,
                    ),
                    VerticalDivider(width: 1, color: borderColor),
                    _attStat(
                      'Alpha',
                      '${_report.alphaCount}',
                      AppColors.danger,
                      mutedColor,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            Text(
              'Capaian Mata Pelajaran (${_report.subjects.length})',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 10),

            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List<Widget>.generate(_report.subjects.length,
                    (int idx) {
                  final ReportCardSubjectData sub = _report.subjects[idx];
                  final Color scoreColor = sub.isPassing
                      ? AppColors.primaryStrong
                      : AppColors.danger;

                  return Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        sub.subjectName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: titleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${sub.subjectCode} • KKM ${sub.kkm} • Predikat ${sub.predicate}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: mutedColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  sub.finalScore.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: scoreColor,
                                  ),
                                ),
                              ],
                            ),
                            if (sub.description.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 6),
                              Text(
                                sub.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedColor,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (idx < _report.subjects.length - 1)
                        Divider(height: 1, color: borderColor),
                    ],
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attStat(
    String label,
    String value,
    Color valueColor,
    Color mutedColor,
  ) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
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
