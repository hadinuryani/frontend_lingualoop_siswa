import 'package:material_ui/material_ui.dart';

/// Pemetaan ikon visual mata pelajaran untuk kartu kelas dan rekap nilai.
class SubjectVisuals {
  SubjectVisuals._();

  static IconData iconFor(int index, String name) {
    final String lower = name.toLowerCase();
    if (lower.contains('biologi') || lower.contains('kimia')) {
      return Icons.biotech_rounded;
    }
    if (lower.contains('web') || lower.contains('pemrograman')) {
      return Icons.code_rounded;
    }
    if (lower.contains('basis data') || lower.contains('database')) {
      return Icons.storage_rounded;
    }
    if (lower.contains('inggris') || lower.contains('bahasa')) {
      return Icons.translate_rounded;
    }
    if (lower.contains('matematika')) {
      return Icons.calculate_outlined;
    }
    const List<IconData> fallbacks = <IconData>[
      Icons.menu_book_rounded,
      Icons.science_outlined,
      Icons.terminal_rounded,
      Icons.auto_stories_outlined,
    ];
    return fallbacks[index % fallbacks.length];
  }
}
