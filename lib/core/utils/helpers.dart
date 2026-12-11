/// Kumpulan helper format teks, tanggal, dan durasi yang dipakai lintas fitur.
class AppHelpers {
  AppHelpers._();

  static String toIsoDate(DateTime date) {
    final String y = date.year.toString();
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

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
}
