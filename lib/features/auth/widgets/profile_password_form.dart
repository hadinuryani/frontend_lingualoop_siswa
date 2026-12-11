import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_input.dart';

/// Form tab "Kata Sandi" pada halaman Profil Siswa.
class ProfilePasswordForm extends StatelessWidget {
  final TextEditingController currentPasswordController;
  final TextEditingController newPasswordController;
  final TextEditingController confirmPasswordController;
  final String? passwordError;
  final VoidCallback onSave;

  const ProfilePasswordForm({
    super.key,
    required this.currentPasswordController,
    required this.newPasswordController,
    required this.confirmPasswordController,
    this.passwordError,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Ubah Kata Sandi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Pastikan kamu menggunakan kata sandi yang kuat dan unik.',
          style: TextStyle(fontSize: 12, color: mutedColor),
        ),
        if (passwordError != null) ...<Widget>[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.danger.withValues(alpha: isDark ? 0.18 : 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.danger.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.error_outline_rounded,
                  size: 17,
                  color: AppColors.danger,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    passwordError!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        AppInput(
          label: 'Kata Sandi Saat Ini',
          requiredField: true,
          isPassword: true,
          prefixIcon: Icons.lock_outline_rounded,
          controller: currentPasswordController,
          hint: 'Masukkan kata sandi lama...',
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'Kata Sandi Baru',
          requiredField: true,
          isPassword: true,
          prefixIcon: Icons.lock_outline_rounded,
          controller: newPasswordController,
          hint: 'Masukkan password baru...',
          helperText: 'Minimal 8 karakter dengan kombinasi huruf dan angka.',
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'Konfirmasi Kata Sandi',
          requiredField: true,
          isPassword: true,
          prefixIcon: Icons.lock_outline_rounded,
          controller: confirmPasswordController,
          hint: 'Ulangi kata sandi baru...',
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Perbarui Kata Sandi',
          onPressed: onSave,
        ),
      ],
    );
  }
}
