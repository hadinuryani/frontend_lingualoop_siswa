import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

/// Service autentikasi siswa (terhubung ke `POST /api/v1/auth/login`).
class AuthService {
  final ApiClient _client;

  AuthService({ApiClient? client}) : _client = client ?? ApiClient.instance;

  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final Map<String, dynamic> res = await _client.post(
      ApiConstants.login,
      body: <String, dynamic>{
        'username': identifier.trim(),
        'password': password,
      },
    );

    final Object? rawData = res['data'];
    if (rawData is! Map<String, dynamic>) {
      throw const ApiException('Format respons login tidak valid.');
    }

    final String token = (rawData['token'] ?? '').toString();
    final Object? rawUser = rawData['user'];
    if (token.isEmpty || rawUser is! Map<String, dynamic>) {
      throw const ApiException('Data akun atau token tidak ditemukan.');
    }

    final UserModel user = UserModel.fromJson(rawUser);
    if (user.role.toLowerCase() != 'student') {
      throw const ApiException(
        'Akun ini bukan akun siswa. Silakan masuk melalui portal web guru/admin.',
      );
    }

    await _client.setSession(token: token, user: user);
    return user;
  }

  Future<void> logout() async {
    await _client.clearSession();
  }
}
