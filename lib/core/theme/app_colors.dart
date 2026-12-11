import 'package:material_ui/material_ui.dart';

/// Palet warna resmi LinguaLoop, disinkronkan dengan frontend React (`src/index.css`).
class AppColors {
  AppColors._();

  // Brand Colors
  static const Color primary = Color(0xFF3EAFB5); // --color-primary / --color-brand
  static const Color primaryStrong = Color(0xFF2F8C91); // --color-brand-strong
  static const Color primaryLight = Color(0xFFE6F6F7); // Soft tint untuk badge/highlight
  static const Color secondary = Color(0xFFFCB32B); // --color-secondary

  // Light Mode Surfaces & Text
  static const Color lightBg = Color(0xFFFFFFFF); // --color-light-bg
  static const Color lightCanvas = Color(0xFFFAFAFA); // Main canvas (#fafafa di TeacherLayout)
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF020202); // --color-light-text / --heading-color
  static const Color lightBodyText = Color(0xFF64748B); // --body-color (slate-500)
  static const Color lightBorder = Color(0xFFE5E7EB); // --def-med
  static const Color lightSurfaceMuted = Color(0xFFF8FAFC); // slate-50

  // Dark Mode Surfaces & Text
  static const Color darkBg = Color(0xFF020202); // --color-dark-bg
  static const Color darkCard = Color(0xFF09090B); // zinc-950
  static const Color darkSurface = Color(0xFF18181B); // zinc-900
  static const Color darkText = Color(0xFFF3F4F6); // --color-dark-text / --heading-color
  static const Color darkBodyText = Color(0xFF9CA3AF); // --body-color (gray-400)
  static const Color darkBorder = Color(0xFF27272A); // --def-med (zinc-800)

  // Semantic / Status Colors (konsisten dengan Tailwind badge di web React)
  static const Color success = Color(0xFF10B981); // emerald-500
  static const Color warning = Color(0xFFF59E0B); // amber-500
  static const Color danger = Color(0xFFF43F5E); // rose-500
  static const Color info = Color(0xFF6366F1); // indigo-500
}
