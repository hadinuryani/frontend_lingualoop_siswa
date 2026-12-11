/// Helper statis untuk parsing JSON secara aman agar tidak terduplikasi di tiap service.
class JsonHelpers {
  JsonHelpers._();

  static Map<String, dynamic> asMap(Object? val) {
    if (val is Map<String, dynamic>) return val;
    return <String, dynamic>{};
  }

  static List<Map<String, dynamic>> asList(Object? val) {
    if (val is List) {
      return val.whereType<Map<String, dynamic>>().toList();
    }
    return <Map<String, dynamic>>[];
  }

  static List<Map<String, dynamic>> extractDataList(Object? raw) {
    if (raw is List) return asList(raw);
    if (raw is Map<String, dynamic>) return asList(raw['data']);
    return <Map<String, dynamic>>[];
  }

  static String str(Object? val, {String fallback = ''}) {
    final String s = (val ?? '').toString().trim();
    return s.isNotEmpty ? s : fallback;
  }

  static int integer(Object? val, {int fallback = 0}) {
    if (val is int) return val;
    if (val is num) return val.toInt();
    return int.tryParse(val?.toString() ?? '') ?? fallback;
  }

  static double decimal(Object? val, {double fallback = 0.0}) {
    if (val is double) return val;
    if (val is num) return val.toDouble();
    return double.tryParse(val?.toString() ?? '') ?? fallback;
  }

  static double? nullableDecimal(Object? val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString());
  }
}
