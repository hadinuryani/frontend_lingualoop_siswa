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
