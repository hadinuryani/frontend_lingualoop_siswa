import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// Menampilkan dialog konfirmasi keluar sesi lalu mengarahkan ke halaman login.
Future<void> showLogoutConfirmDialog(
  BuildContext context, {
  AuthService? authService,
}) async {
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

  if (confirmed == true && context.mounted) {
    await (authService ?? AuthService()).logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }
}
