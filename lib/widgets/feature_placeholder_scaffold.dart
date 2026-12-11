import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';

/// Placeholder reusable sementara untuk setiap layar fitur yang belum diisi UI final.
class FeaturePlaceholderScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool showAppBar;

  const FeaturePlaceholderScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.showAppBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(title)) : null,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
