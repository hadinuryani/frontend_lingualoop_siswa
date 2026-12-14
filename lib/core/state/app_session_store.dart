import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';

/// State sesi aplikasi ringan berbasis [ChangeNotifier] untuk menyinkronkan
/// nama siswa, status login, dan jumlah notifikasi belum dibaca di seluruh layar.
class AppSessionStore extends ChangeNotifier {
  AppSessionStore._();

  static final AppSessionStore instance = AppSessionStore._();

  static const String _prefThemeModeKey = 'app_theme_mode';

  UserModel? _user;
  String? _avatarOverride;
  int _unreadNotificationsCount = 0;
  Duration _serverOffset = Duration.zero;
  ThemeMode _themeMode = ThemeMode.system;
  Future<void> Function(bool currentlyDark, Offset? origin)? _themeRevealHandler;

  UserModel? get user => _user;
  ThemeMode get themeMode => _themeMode;
  String get displayName =>
      (_user?.fullName.trim().isNotEmpty ?? false)
          ? _user!.fullName
          : 'Siswa LinguaLoop';
  DateTime get serverNow => DateTime.now().add(_serverOffset);
  String? get avatarUrl {
    final String? raw = _avatarOverride ?? _user?.avatarUrl;
    if (raw == null || raw.trim().isEmpty) return null;
    return raw.trim();
  }

  bool get hasUnreadNotifications => _unreadNotificationsCount > 0;

  void setUser(UserModel? user) {
    _user = user;
    _avatarOverride = null;
    notifyListeners();
  }

  void updateAvatarUrl(String? url) {
    final String? cleaned =
        (url != null && url.trim().isNotEmpty) ? url.trim() : null;
    _avatarOverride = cleaned;
    if (_user != null) {
      _user = UserModel(
        id: _user!.id,
        email: _user!.email,
        username: _user!.username,
        fullName: _user!.fullName,
        role: _user!.role,
        avatarUrl: cleaned,
        isActive: _user!.isActive,
      );
    }
    notifyListeners();
  }

  void updateDisplayName(String fullName) {
    if (_user == null || fullName.trim().isEmpty) return;
    _user = UserModel(
      id: _user!.id,
      email: _user!.email,
      username: _user!.username,
      fullName: fullName.trim(),
      role: _user!.role,
      avatarUrl: _user!.avatarUrl,
      isActive: _user!.isActive,
    );
    notifyListeners();
  }

  void setUnreadNotificationsCount(int count) {
    final int safe = count < 0 ? 0 : count;
    if (_unreadNotificationsCount == safe) return;
    _unreadNotificationsCount = safe;
    notifyListeners();
  }

  void decrementUnreadNotifications() {
    if (_unreadNotificationsCount <= 0) return;
    _unreadNotificationsCount--;
    notifyListeners();
  }

  void syncServerTime(String? rawIso) {
    final String trimmed = (rawIso ?? '').trim();
    if (trimmed.isEmpty) return;
    final DateTime? parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return;
    _serverOffset = parsed.toLocal().difference(DateTime.now());
  }

  Future<void> loadThemeMode() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 2));
      final String? saved = prefs.getString(_prefThemeModeKey);
      if (saved == 'light') {
        _themeMode = ThemeMode.light;
      } else if (saved == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (saved == 'system') {
        _themeMode = ThemeMode.system;
      }
      notifyListeners();
    } catch (_) {
      // Gunakan default ThemeMode.system bila SharedPreferences tidak tersedia.
    }
  }

  Future<void> _persistThemeMode(ThemeMode mode) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefThemeModeKey, mode.name);
    } catch (_) {}
  }

  void registerThemeRevealHandler(
    Future<void> Function(bool currentlyDark, Offset? origin)? handler,
  ) {
    _themeRevealHandler = handler;
  }

  Future<void> toggleDarkModeWithReveal(
    bool currentlyDark, {
    Offset? origin,
  }) async {
    if (_themeRevealHandler != null) {
      await _themeRevealHandler!(currentlyDark, origin);
    } else {
      toggleDarkMode(currentlyDark);
    }
  }

  void toggleDarkMode(bool currentlyDark) {
    _themeMode = currentlyDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    _persistThemeMode(_themeMode);
  }

  void reset() {
    _user = null;
    _avatarOverride = null;
    _unreadNotificationsCount = 0;
    notifyListeners();
  }
}
