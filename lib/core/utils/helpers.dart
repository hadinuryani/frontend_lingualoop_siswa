/// Kumpulan helper format teks, tanggal, dan durasi yang dipakai lintas fitur.
class AppHelpers {
  AppHelpers._();

  static const List<String> indonesianWeekdays = <String>[
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> indonesianMonths = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String toIsoDate(DateTime date) {
    final String y = date.year.toString();
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String indonesianDayName(DateTime date) =>
      indonesianWeekdays[date.weekday - 1];

  static String formatIndonesianDate(
    DateTime date, {
    bool includeYear = true,
  }) {
    final String base =
        '${indonesianDayName(date)}, ${date.day} ${indonesianMonths[date.month - 1]}';
    return includeYear ? '$base ${date.year}' : base;
  }

  static String formatMonthYear(DateTime date) =>
      '${indonesianMonths[date.month - 1]} ${date.year}';

  static String formatCountdown(int totalSeconds) {
    final int safe = totalSeconds < 0 ? 0 : totalSeconds;
    final int mins = safe ~/ 60;
    final int secs = safe % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  static String initialFromName(String fullName, {String fallback = 'S'}) {
    final String trimmed = fullName.trim();
    if (trimmed.isEmpty) return fallback;
    return trimmed[0].toUpperCase();
  }

  static String subjectMonogram(String code) {
    final String clean = code.split('-').first.trim();
    if (clean.isEmpty) return 'MP';
    return clean.length > 4
        ? clean.substring(0, 4).toUpperCase()
        : clean.toUpperCase();
  }

  static String derivePredicate(double score) {
    if (score >= 90) return 'A';
    if (score >= 83) return 'B+';
    if (score >= 75) return 'B';
    if (score >= 65) return 'C+';
    if (score > 0) return 'C';
    return '-';
  }

  static String questionTypeLabel({
    String submissionType = '',
    String typeLabel = '',
  }) {
    final String sub = submissionType.toUpperCase();
    final String typeLower = typeLabel.toLowerCase();
    if (sub == 'QUIZ' ||
        typeLower.contains('quiz') ||
        typeLower.contains('kuis')) {
      return 'Pilihan Ganda';
    }
    if (sub == 'FILE') {
      return 'Upload File';
    }
    return 'Essay & Upload';
  }

  /// Mengubah path relatif atau URL `localhost`/`127.0.0.1` dari backend menjadi URL origin aktif.
  static String? resolveMediaUrl(String? rawUrl, String apiBaseUrl) {
    final String trimmed = (rawUrl ?? '').trim();
    if (trimmed.isEmpty) return null;

    final Uri apiUri = Uri.parse(apiBaseUrl);
    final String origin =
        '${apiUri.scheme}://${apiUri.host}${apiUri.hasPort ? ':${apiUri.port}' : ''}';

    if (trimmed.startsWith('/')) {
      return '$origin$trimmed';
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final Uri? parsed = Uri.tryParse(trimmed);
      if (parsed != null &&
          (parsed.host == 'localhost' || parsed.host == '127.0.0.1')) {
        return '$origin${parsed.path}${parsed.hasQuery ? '?${parsed.query}' : ''}';
      }
      return trimmed;
    }

    return null;
  }
}
