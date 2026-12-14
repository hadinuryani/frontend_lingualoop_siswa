import 'package:material_ui/material_ui.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../widgets/app_card.dart';
import '../models/class_models.dart';

/// Tab Orang pada Detail Kelas, padanan `PeopleTab.jsx` di web React.
class ClassPeopleTab extends StatefulWidget {
  final ClassMembersData members;

  const ClassPeopleTab({
    super.key,
    required this.members,
  });

  @override
  State<ClassPeopleTab> createState() => _ClassPeopleTabState();
}

class _ClassPeopleTabState extends State<ClassPeopleTab> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final List<ClassMemberItem> teachers = widget.members.teachers;
    final List<ClassMemberItem> allStudents = widget.members.students;
    final String q = _query.trim().toLowerCase();
    final List<ClassMemberItem> students = q.isEmpty
        ? allStudents
        : allStudents
            .where(
              (ClassMemberItem s) =>
                  s.fullName.toLowerCase().contains(q) ||
                  s.nis.toLowerCase().contains(q),
            )
            .toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: <Widget>[
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.school_outlined,
                            size: 16,
                            color: AppColors.primaryStrong,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Guru',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: titleColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${teachers.length} guru',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: bodyColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (teachers.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Data guru pengampu belum tersedia.',
                    style: TextStyle(fontSize: 12, color: bodyColor),
                  ),
                )
              else
                ...teachers.map((ClassMemberItem t) {
                  final String subtitleParts = <String>[
                    if (t.roleLabel.isNotEmpty) t.roleLabel,
                    if (t.nip.isNotEmpty) 'NIP ${t.nip}',
                  ].join(' • ');
                  final bool hasDetails = t.nip.isNotEmpty ||
                      t.email.isNotEmpty ||
                      t.phone.isNotEmpty;

                  return InkWell(
                    onTap: hasDetails
                        ? () => _showTeacherProfileSheet(context, t)
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: borderColor)),
                      ),
                      child: Row(
                        children: <Widget>[
                          _MemberAvatar(
                            name: t.fullName,
                            photoUrl: t.photo,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  t.fullName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                  ),
                                ),
                                if (subtitleParts.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitleParts,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: bodyColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (hasDetails)
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: bodyColor,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.people_outline_rounded,
                                size: 16,
                                color: AppColors.primaryStrong,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Siswa',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${allStudents.length} siswa',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: bodyColor,
                          ),
                        ),
                      ],
                    ),
                    if (allStudents.length > 6) ...<Widget>[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _searchController,
                        onChanged: (String v) => setState(() => _query = v),
                        style: TextStyle(fontSize: 12, color: titleColor),
                        decoration: InputDecoration(
                          hintText: 'Cari nama siswa atau NIS...',
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            size: 16,
                            color: bodyColor,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (students.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    allStudents.isEmpty
                        ? 'Belum ada daftar siswa di kelas ini.'
                        : 'Siswa tidak ditemukan.',
                    style: TextStyle(fontSize: 12, color: bodyColor),
                  ),
                )
              else
                ...students.map((ClassMemberItem s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: borderColor)),
                    ),
                    child: Row(
                      children: <Widget>[
                        _MemberAvatar(
                          name: s.fullName,
                          photoUrl: s.photo,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      s.fullName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                  ),
                                  if (s.isMe) ...<Widget>[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'Kamu',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryStrong,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (s.nis.isNotEmpty)
                                Text(
                                  'NIS ${s.nis}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: bodyColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
  void _showTeacherProfileSheet(BuildContext context, ClassMemberItem teacher) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color bodyColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _MemberAvatar(
                      name: teacher.fullName,
                      photoUrl: teacher.photo,
                      size: 52,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            teacher.fullName,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            teacher.roleLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (teacher.nip.isNotEmpty)
                  _TeacherInfoRow(
                    icon: Icons.badge_outlined,
                    label: 'NIP',
                    value: teacher.nip,
                    titleColor: titleColor,
                    bodyColor: bodyColor,
                  ),
                if (teacher.email.isNotEmpty)
                  _TeacherInfoRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: teacher.email,
                    titleColor: titleColor,
                    bodyColor: bodyColor,
                  ),
                if (teacher.phone.isNotEmpty)
                  _TeacherInfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Telepon',
                    value: teacher.phone,
                    titleColor: titleColor,
                    bodyColor: bodyColor,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TeacherInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color titleColor;
  final Color bodyColor;

  const _TeacherInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.titleColor,
    required this.bodyColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 17, color: bodyColor),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: bodyColor),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: titleColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  final String name;
  final String? photoUrl;
  final double size;

  const _MemberAvatar({
    required this.name,
    this.photoUrl,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final String? resolvedUrl =
        AppHelpers.resolveMediaUrl(photoUrl, ApiConstants.baseUrl);
    final Widget fallback = Text(
      AppHelpers.initialFromName(name),
      style: TextStyle(
        fontSize: size * 0.35,
        fontWeight: FontWeight.w800,
        color: AppColors.primaryStrong,
      ),
    );

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: 0.14),
      ),
      child: resolvedUrl != null
          ? ClipOval(
              child: Image.network(
                resolvedUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(child: fallback),
              ),
            )
          : fallback,
    );
  }
}
