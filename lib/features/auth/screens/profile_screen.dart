import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/state/app_session_store.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/responsive.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../services/student_portal_service.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_error_banner.dart';
import '../widgets/profile_info_form.dart';
import '../widgets/profile_password_form.dart';

/// Fitur 1: Halaman Profil & Pengaturan Akun Siswa.
class ProfileScreen extends StatefulWidget {
  final bool showAppBar;

  const ProfileScreen({super.key, this.showAppBar = true});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final StudentPortalService _portalService = StudentPortalService();
  final AuthService _authService = AuthService();
  final ImagePicker _imagePicker = ImagePicker();

  int _activeTabIndex = 0; // 0: Profil | 1: Kata Sandi
  bool _hasCustomPhoto = false;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  String? _photoUrl;
  String? _localPhotoPath;
  String _addressRegion = '';

  final TextEditingController _phoneController = TextEditingController(
    text: '081234567890',
  );
  final TextEditingController _addressController = TextEditingController();

  String _fullName = 'Siswa LinguaLoop';
  String _nis = 'S-20001';
  String _username = '@student';
  String _email = 'student@lingualoop.com';
  String _classAndHomeroom = 'XI IPA 1';

  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  String? _passwordError;

  String? _profileError;

  @override
  void initState() {
    super.initState();
    if (ApiClient.instance.isAuthenticated) {
      _phoneController.text = '';
      _fullName = AppSessionStore.instance.displayName;
      _nis = '-';
      _username = (ApiClient.instance.currentUser?.username.isNotEmpty ?? false)
          ? '@${ApiClient.instance.currentUser!.username}'
          : '-';
      _email = ApiClient.instance.currentUser?.email ?? '-';
      _classAndHomeroom = '-';
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    setState(() => _profileError = null);
    try {
      final StudentProfileData p = await _portalService.fetchProfile();
      if (!mounted) return;
      final String homeroomSuffix =
          (p.homeroomTeacher.isNotEmpty && p.homeroomTeacher != '-')
              ? ' • Wali: ${p.homeroomTeacher}'
              : '';
      setState(() {
        _fullName = p.fullName;
        _nis = p.nis;
        _username = p.username.startsWith('@') ? p.username : '@${p.username}';
        _email = p.email;
        _classAndHomeroom = '${p.className} • ${p.majorName}$homeroomSuffix';
        _phoneController.text = p.phone;
        _addressRegion = p.addressRegion;
        _addressController.text = p.addressDetail;
        _photoUrl = p.photo;
        _hasCustomPhoto = p.photo != null && p.photo!.isNotEmpty;
      });
      AppSessionStore.instance.updateDisplayName(p.fullName);
      AppSessionStore.instance.updateAvatarUrl(p.photo);
      ApiClient.instance.updateCachedUser(
        fullName: p.fullName,
        avatarUrl: p.photo,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _profileError = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _profileError = 'Gagal memuat profil siswa dari server.');
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  List<String> get _incompleteFields {
    final List<String> missing = <String>[];
    if (_phoneController.text.trim().isEmpty) missing.add('Nomor Telepon');
    if (_addressController.text.trim().isEmpty) missing.add('Alamat');
    return missing;
  }

  Future<void> _copyToClipboard(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label berhasil disalin!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _resolvePhotoUrl(String rawUrl) {
    return AppHelpers.resolveMediaUrl(rawUrl, ApiConstants.baseUrl) ?? rawUrl;
  }

  Future<void> _showPhotoSourceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'Pilih Sumber Foto Profil',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryStrong,
                  ),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAndUploadPhoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_camera_outlined,
                    color: AppColors.primaryStrong,
                  ),
                  title: const Text('Ambil Foto (Kamera)'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickAndUploadPhoto(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    XFile? picked;
    try {
      picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1024,
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Gagal membuka pemilih foto.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (picked == null || !mounted) return;

    setState(() {
      _localPhotoPath = picked!.path;
      _hasCustomPhoto = true;
      _isUploadingPhoto = ApiClient.instance.isAuthenticated;
    });

    if (!ApiClient.instance.isAuthenticated) {
      AppSessionStore.instance.updateAvatarUrl(picked.path);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil diperbarui (mode preview).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final Map<String, String> uploaded = await _portalService.uploadFile(
        filePath: picked.path,
        resourceType: 'avatars',
      );
      final String uploadedUrl = uploaded['url'] ?? '';
      if (uploadedUrl.isEmpty) {
        throw const ApiException('Server tidak mengembalikan URL foto.');
      }

      final StudentProfileData updated = await _portalService.updateProfile(
        photo: uploadedUrl,
        phone: _phoneController.text,
        addressRegion: _addressRegion,
        addressDetail: _addressController.text,
      );

      if (!mounted) return;
      final String finalUrl = updated.photo ?? uploadedUrl;
      setState(() {
        _photoUrl = finalUrl;
        _hasCustomPhoto = true;
      });
      AppSessionStore.instance.updateAvatarUrl(finalUrl);
      ApiClient.instance.updateCachedUser(avatarUrl: finalUrl);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil diperbarui!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  Future<void> _confirmDeletePhoto() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Hapus Foto Profil?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'Apakah kamu yakin ingin menghapus foto profil saat ini?',
            style: TextStyle(fontSize: 13),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Ya, Hapus Foto'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      if (ApiClient.instance.isAuthenticated) {
        setState(() => _isUploadingPhoto = true);
        try {
          await _portalService.updateProfile(
            photo: '',
            phone: _phoneController.text,
            addressRegion: _addressRegion,
            addressDetail: _addressController.text,
          );
        } on ApiException catch (e) {
          if (!mounted) return;
          setState(() => _isUploadingPhoto = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: AppColors.danger,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
      }

      if (!mounted) return;
      setState(() {
        _localPhotoPath = null;
        _photoUrl = null;
        _hasCustomPhoto = false;
        _isUploadingPhoto = false;
      });
      AppSessionStore.instance.updateAvatarUrl(null);
      ApiClient.instance.updateCachedUser(clearAvatar: true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmSaveProfile() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Simpan Perubahan Profil?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'Apakah kamu yakin ingin menyimpan perubahan kontak profil ini?',
            style: TextStyle(fontSize: 13),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Ya, Simpan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isSaving = true);
    try {
      if (ApiClient.instance.isAuthenticated) {
        final StudentProfileData updated = await _portalService.updateProfile(
          photo: _hasCustomPhoto ? _photoUrl : null,
          phone: _phoneController.text,
          addressRegion: _addressRegion,
          addressDetail: _addressController.text,
        );
        if (!mounted) return;
        setState(() {
          _phoneController.text = updated.phone;
          _addressController.text = updated.addressDetail;
        });
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perubahan profil berhasil disimpan!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), behavior: SnackBarBehavior.floating),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _handleSavePassword() async {
    final String current = _currentPasswordController.text;
    final String next = _newPasswordController.text;
    final String confirm = _confirmPasswordController.text;

    if (current.isEmpty) {
      setState(() => _passwordError = 'Masukkan kata sandi saat ini.');
      return;
    }
    if (next.length < 8) {
      setState(() => _passwordError = 'Kata sandi baru minimal 8 karakter.');
      return;
    }
    if (next != confirm) {
      setState(() => _passwordError = 'Konfirmasi kata sandi tidak cocok.');
      return;
    }

    if (ApiClient.instance.isAuthenticated) {
      try {
        await _portalService.changePassword(
          currentPassword: current,
          newPassword: next,
          confirmPassword: confirm,
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _passwordError = e.message);
        return;
      }
    }

    if (!mounted) return;
    setState(() {
      _passwordError = null;
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Kata sandi berhasil diperbarui!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Konfirmasi Keluar',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari sesi LinguaLoop ini?',
            style: TextStyle(fontSize: 13),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Ya, Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      await _authService.logout();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (Route<dynamic> route) => false,
      );
    }
  }

  Widget _buildAvatarContent(String initialLetter) {
    final Widget fallbackText = Text(
      initialLetter,
      style: const TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: AppColors.primary,
      ),
    );

    if (_localPhotoPath != null && _localPhotoPath!.isNotEmpty) {
      return ClipOval(
        child: Image.file(
          File(_localPhotoPath!),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackText,
        ),
      );
    }

    if (_hasCustomPhoto && _photoUrl != null && _photoUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          _resolvePhotoUrl(_photoUrl!),
          width: 96,
          height: 96,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackText,
        ),
      );
    }

    return fallbackText;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor = isDark ? AppColors.darkBg : AppColors.lightCanvas;
    final Color surfaceColor = isDark ? AppColors.darkCard : AppColors.lightBg;
    final Color titleColor = isDark
        ? AppColors.darkText
        : const Color(0xFF1E293B);
    final Color mutedColor = isDark
        ? AppColors.darkBodyText
        : AppColors.lightBodyText;
    final List<String> missing = _incompleteFields;
    final String initialLetter = AppHelpers.initialFromName(_fullName);

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: widget.showAppBar
          ? AppBar(
              backgroundColor: surfaceColor,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_rounded, color: titleColor),
                onPressed: () => Navigator.pop(context),
              ),
              titleSpacing: 0,
              title: Text(
                'Profil Siswa',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadProfile,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppResponsive.centeredPagePadding(
            context,
            maxWidth: 720,
            bottom: widget.showAppBar ? 32 : 104,
          ),
          children: <Widget>[
            if (_profileError != null) ...<Widget>[
              AppErrorBanner(
                message: _profileError!,
                onRetry: _loadProfile,
              ),
              const SizedBox(height: 16),
            ],
            if (missing.isNotEmpty) ...<Widget>[
            _buildIncompleteBanner(
              missing: missing,
              isDark: isDark,
              titleColor: titleColor,
              bodyColor: mutedColor,
            ),
            const SizedBox(height: 16),
          ],

          // Kartu Identitas & Foto Profil
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: <Widget>[
                Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.14),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          width: 2.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: _buildAvatarContent(initialLetter),
                    ),
                    if (_isUploadingPhoto)
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.35),
                        ),
                        alignment: Alignment.center,
                        child: const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _fullName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _classAndHomeroom,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    FilledButton(
                      onPressed:
                          _isUploadingPhoto ? null : _showPhotoSourceSheet,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Ganti Foto',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _hasCustomPhoto && !_isUploadingPhoto
                          ? _confirmDeletePhoto
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.darkSurface
                            : const Color(0xFFE2E8F0),
                        foregroundColor: isDark
                            ? AppColors.darkText
                            : const Color(0xFF334155),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 11,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Hapus Foto',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Format JPG, PNG atau GIF. Ukuran file maksimal 2 MB.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: mutedColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tab Selector (Profil & Kata Sandi)
          AppCard(
            padding: const EdgeInsets.all(6),
            child: Row(
              children: <Widget>[
                _buildTabButton(
                  index: 0,
                  label: 'Profil',
                  icon: Icons.person_outline_rounded,
                  mutedColor: mutedColor,
                ),
                const SizedBox(width: 4),
                _buildTabButton(
                  index: 1,
                  label: 'Kata Sandi',
                  icon: Icons.lock_outline_rounded,
                  mutedColor: mutedColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppCard(
            padding: const EdgeInsets.all(20),
            child: IndexedStack(
              index: _activeTabIndex,
              children: <Widget>[
                ProfileInfoForm(
                  nis: _nis,
                  fullName: _fullName,
                  username: _username,
                  email: _email,
                  phoneController: _phoneController,
                  addressController: _addressController,
                  isSaving: _isSaving,
                  onSave: _confirmSaveProfile,
                  onCopy: _copyToClipboard,
                  onFieldChanged: () => setState(() {}),
                ),
                ProfilePasswordForm(
                  currentPasswordController: _currentPasswordController,
                  newPasswordController: _newPasswordController,
                  confirmPasswordController: _confirmPasswordController,
                  passwordError: _passwordError,
                  onSave: _handleSavePassword,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AppButton(
            label: 'Keluar dari Akun',
            icon: Icons.logout_rounded,
            isOutlined: true,
            foregroundColor: AppColors.danger,
            onPressed: _confirmLogout,
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildIncompleteBanner({
    required List<String> missing,
    required bool isDark,
    required Color titleColor,
    required Color bodyColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: isDark ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: isDark ? 0.35 : 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              size: 19,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'Profil Belum Lengkap!',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${missing.length} Data Kosong',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Mohon melengkapi bidang berikut agar kontak tetap aktif: ${missing.join(', ')}.',
                  style: TextStyle(fontSize: 12, height: 1.4, color: bodyColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required String label,
    required IconData icon,
    required Color mutedColor,
  }) {
    final bool isActive = _activeTabIndex == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _activeTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 16,
                color: isActive ? AppColors.primary : mutedColor,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    color: isActive ? AppColors.primary : mutedColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
