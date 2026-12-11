import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../data/class_preview_data.dart';
import '../models/class_models.dart';

/// Fitur 4: Halaman Daftar Mata Pelajaran / Ruang Kelas Siswa
/// (styling identik dengan daftar kartu kelas pada `Teacher/Classes/index.jsx`).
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
  String _filterMode = 'Semua'; // 'Semua' | 'Ada Tugas'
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
      final StudentClassesData data = await _service.fetchClasses();
      if (!mounted) return;
      setState(() {
        _className = data.className;
        _classes = data.items;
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
    return _classes.where((item) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.subjectName.toLowerCase().contains(q) ||
          item.teacherName.toLowerCase().contains(q) ||
          item.subjectCode.toLowerCase().contains(q);
      final matchesFilter = _filterMode == 'Semua' || item.pendingTasksCount > 0;
      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final mutedColor = isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final cardBg = isDark ? AppColors.darkCard : AppColors.lightCard;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final pillBg = isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9);

    final filtered = _filteredClasses;

    final bodyContent = RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _loadClasses,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 104),
        children: [
        // Search Bar + Filter Chip (identik Search & Filter Bar di Teacher/Classes)
        Row(
          children: [
            Expanded(
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 18, color: mutedColor),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: TextStyle(fontSize: 13, color: titleColor),
                        decoration: InputDecoration(
                          hintText: 'Cari mata pelajaran atau guru...',
                          hintStyle: TextStyle(fontSize: 13, color: mutedColor),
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
                        child: Icon(Icons.close_rounded, size: 16, color: mutedColor),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: _filterMode == 'Ada Tugas' ? AppColors.primary : cardBg,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => setState(() {
                  _filterMode = _filterMode == 'Semua' ? 'Ada Tugas' : 'Semua';
                }),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _filterMode == 'Ada Tugas' ? AppColors.primary : borderColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.filter_list_rounded,
                        size: 16,
                        color: _filterMode == 'Ada Tugas' ? Colors.white : mutedColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _filterMode == 'Ada Tugas' ? 'Ada Tugas' : 'Semua',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _filterMode == 'Ada Tugas' ? Colors.white : titleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (_isLoading) ...[
          const LinearProgressIndicator(minHeight: 2.5, color: AppColors.primary),
          const SizedBox(height: 12),
        ],
        if (_errorMessage != null) ...[
          AppErrorBanner(
            message: _errorMessage!,
            onRetry: _loadClasses,
          ),
          const SizedBox(height: 14),
        ],

        // Section Header ("Kelas ..." + pill "X mapel aktif")
        Row(
          children: [
            Text(
              'Kelas $_className',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${filtered.length} mapel aktif',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: mutedColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Empty State atau Daftar Kartu Mapel
        if (filtered.isEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            child: Column(
              children: [
                Text(
                  'Mata pelajaran tidak ditemukan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Coba ubah kata kunci pencarian atau reset filter.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: mutedColor),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _filterMode = 'Semua';
                    });
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text(
                    'Reset Filter',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          )
        else
          ...filtered.map((cls) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isDark
                      ? null
                      : <BoxShadow>[
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                ),
                child: AppCard(
                  padding: const EdgeInsets.all(20),
                  borderColor: isDark
                      ? AppColors.darkBorder
                      : const Color(0xFFE5E7EB).withValues(alpha: 0.8),
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.classDetail,
                    arguments: cls,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Header: White/Zinc-900 Icon Box + Subject Name + Teacher (identik Teacher/Classes)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurface : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : const Color(0xFFF3F4F6),
                              ),
                              boxShadow: isDark
                                  ? null
                                  : <BoxShadow>[
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.03),
                                        blurRadius: 3,
                                        offset: const Offset(0, 1),
                                      ),
                                    ],
                            ),
                            child: Icon(cls.icon, size: 22, color: cls.accentColor),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cls.subjectName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                    height: 1.25,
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
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Middle Row: Room | Time | Day (identik Users | Clock | Calendar)
                      Row(
                        children: [
                          Icon(
                            Icons.meeting_room_outlined,
                            size: 16,
                            color: const Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              cls.room,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: mutedColor,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '|',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF3F3F46)
                                    : const Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cls.scheduleTime,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: mutedColor,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '|',
                              style: TextStyle(
                                color: isDark
                                    ? const Color(0xFF3F3F46)
                                    : const Color(0xFFCBD5E1),
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: Color(0xFF94A3B8),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            cls.scheduleDay,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: mutedColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Divider + Bottom CTA ("Buka kelas ›")
                      Container(
                        padding: const EdgeInsets.only(top: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: isDark
                                  ? AppColors.darkBorder.withValues(alpha: 0.8)
                                  : const Color(0xFFF3F4F6),
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Buka kelas',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? const Color(0xFFE2E8F0)
                                    : const Color(0xFF334155),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFF94A3B8),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );

    if (!widget.showAppBar) return bodyContent;

    return Scaffold(
      appBar: AppBar(title: const Text('Kelas & Mapel')),
      body: bodyContent,
    );
  }
}
