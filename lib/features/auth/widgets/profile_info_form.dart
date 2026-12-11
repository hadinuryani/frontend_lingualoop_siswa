import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_input.dart';

/// Form tab "Profil" berisi data identitas terkunci + field kontak yang dapat diedit siswa.
class ProfileInfoForm extends StatelessWidget {
  final String nis;
  final String fullName;
  final String username;
  final String email;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final bool isSaving;
  final VoidCallback onSave;
  final void Function(String value, String label) onCopy;
  final VoidCallback onFieldChanged;

  const ProfileInfoForm({
    super.key,
    required this.nis,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phoneController,
    required this.addressController,
    required this.isSaving,
    required this.onSave,
    required this.onCopy,
    required this.onFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color titleColor =
        isDark ? AppColors.darkText : const Color(0xFF1E293B);
    final Color mutedColor =
        isDark ? AppColors.darkBodyText : AppColors.lightBodyText;
    final Color borderColor =
        isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ReadOnlyField(
          label: 'NIS (Nomor Induk Siswa)',
          value: nis,
          isDark: isDark,
          titleColor: titleColor,
          mutedColor: mutedColor,
          borderColor: borderColor,
        ),
        const SizedBox(height: 14),
        _ReadOnlyField(
          label: 'Nama Lengkap',
          value: fullName,
          isDark: isDark,
          titleColor: titleColor,
          mutedColor: mutedColor,
          borderColor: borderColor,
        ),
        const SizedBox(height: 14),
        _ReadOnlyField(
          label: 'Username',
          value: username,
          onCopy: () => onCopy(username, 'Username'),
          isDark: isDark,
          titleColor: titleColor,
          mutedColor: mutedColor,
          borderColor: borderColor,
        ),
        const SizedBox(height: 14),
        _ReadOnlyField(
          label: 'Email',
          value: email,
          prefixIcon: Icons.mail_outline_rounded,
          onCopy: () => onCopy(email, 'Email'),
          isDark: isDark,
          titleColor: titleColor,
          mutedColor: mutedColor,
          borderColor: borderColor,
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'Nomor Telepon / WhatsApp',
          prefixIcon: Icons.phone_outlined,
          controller: phoneController,
          keyboardType: TextInputType.phone,
          hint: '081234567890',
          onChanged: (_) => onFieldChanged(),
        ),
        const SizedBox(height: 14),
        AppInput(
          label: 'Alamat Domisili',
          prefixIcon: Icons.location_on_outlined,
          controller: addressController,
          hint: 'Nama Jalan, No. Rumah, Kota...',
          onChanged: (_) => onFieldChanged(),
        ),
        const SizedBox(height: 20),
        AppButton(
          label: 'Simpan Perubahan',
          isLoading: isSaving,
          onPressed: onSave,
        ),
      ],
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final IconData? prefixIcon;
  final VoidCallback? onCopy;
  final bool isDark;
  final Color titleColor;
  final Color mutedColor;
  final Color borderColor;

  const _ReadOnlyField({
    required this.label,
    required this.value,
    this.prefixIcon,
    this.onCopy,
    required this.isDark,
    required this.titleColor,
    required this.mutedColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: mutedColor,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: <Widget>[
              if (prefixIcon != null) ...<Widget>[
                Icon(prefixIcon, size: 17, color: mutedColor),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: titleColor.withValues(alpha: 0.8),
                  ),
                ),
              ),
              if (onCopy != null)
                InkWell(
                  onTap: onCopy,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: mutedColor,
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
