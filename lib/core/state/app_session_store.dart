import 'package:material_ui/material_ui.dart';
import '../../models/user_model.dart';

/// State sesi aplikasi ringan berbasis [ChangeNotifier] untuk menyinkronkan
/// nama siswa, status login, dan jumlah notifikasi belum dibaca di seluruh layar.
class AppSessionStore extends ChangeNotifier {
  AppSessionStore._();

  static final AppSessionStore instance = AppSessionStore._();

  UserModel? _user;
  int _unreadNotificationsCount = 3;

  UserModel? get user => _user;
  String get displayName =>
      (_user?.fullName.trim().isNotEmpty ?? false)
          ? _user!.fullName
          : 'Siswa LinguaLoop';
  int get unreadNotificationsCount => _unreadNotificationsCount;
  bool get hasUnreadNotifications => _unreadNotificationsCount > 0;

  void setUser(UserModel? user) {
    _user = user;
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

  void reset() {
    _user = null;
    _unreadNotificationsCount = 0;
    notifyListeners();
  }
}
