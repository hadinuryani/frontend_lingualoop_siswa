import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';
import '../state/app_session_store.dart';
import '../../models/user_model.dart';
import '../../routes/app_routes.dart';

/// Exception terstruktur untuk error request HTTP ke backend LinguaLoop.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// HTTP client ringan berbasis `dart:io` dengan dukungan Bearer token session & multipart upload.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String _prefTokenKey = 'auth_token';
  static const String _prefUserKey = 'auth_user_json';

  String? _token;
  UserModel? _currentUser;

  String? get token => _token;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Future<void> setSession({
    required String token,
    required UserModel user,
  }) async {
    _token = token;
    _currentUser = user;
    AppSessionStore.instance.setUser(user);
    await _persistSession(token: token, user: user);
  }

  Future<void> updateCachedUser({
    String? fullName,
    String? avatarUrl,
    bool clearAvatar = false,
  }) async {
    final UserModel? u = _currentUser;
    if (u == null || _token == null || _token!.isEmpty) return;
    final UserModel updated = UserModel(
      id: u.id,
      email: u.email,
      username: u.username,
      fullName: (fullName != null && fullName.trim().isNotEmpty)
          ? fullName.trim()
          : u.fullName,
      role: u.role,
      avatarUrl: clearAvatar ? null : (avatarUrl ?? u.avatarUrl),
      isActive: u.isActive,
    );
    _currentUser = updated;
    await _persistSession(token: _token!, user: updated);
  }

  Future<bool> restoreSession() async {
    if (isAuthenticated) return true;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance()
          .timeout(const Duration(seconds: 2));
      final String? savedToken = prefs.getString(_prefTokenKey);
      final String? savedUserJson = prefs.getString(_prefUserKey);
      if (savedToken == null ||
          savedToken.isEmpty ||
          savedUserJson == null ||
          savedUserJson.isEmpty) {
        return false;
      }

      if (_isJwtExpired(savedToken)) {
        await clearSession();
        return false;
      }

      final Object? decoded = jsonDecode(savedUserJson);
      if (decoded is! Map<String, dynamic>) {
        await clearSession();
        return false;
      }

      final UserModel user = UserModel.fromJson(decoded);
      if (user.role.toLowerCase() != 'student') {
        await clearSession();
        return false;
      }

      _token = savedToken;
      _currentUser = user;
      AppSessionStore.instance.setUser(user);
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> clearSession() async {
    _token = null;
    _currentUser = null;
    AppSessionStore.instance.reset();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefTokenKey);
      await prefs.remove(_prefUserKey);
    } on MissingPluginException {
      // Aman diabaikan pada environment test headless.
    } on PlatformException {
      // Aman diabaikan jika penyimpanan gagal diakses.
    } catch (_) {}
  }

  Future<void> _persistSession({
    required String token,
    required UserModel user,
  }) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefTokenKey, token);
      await prefs.setString(_prefUserKey, jsonEncode(user.toJson()));
    } on MissingPluginException {
      // Aman diabaikan pada environment test headless.
    } on PlatformException {
      // Aman diabaikan jika penyimpanan gagal diakses.
    } catch (_) {}
  }

  bool _isJwtExpired(String jwt) {
    try {
      final List<String> parts = jwt.split('.');
      if (parts.length != 3) return false;
      final String normalized = base64Url.normalize(parts[1]);
      final String payloadStr = utf8.decode(base64Url.decode(normalized));
      final Object? payload = jsonDecode(payloadStr);
      if (payload is! Map<String, dynamic>) return false;
      final Object? rawExp = payload['exp'];
      if (rawExp is num) {
        final int expMillis = rawExp.toInt() * 1000;
        return DateTime.now().millisecondsSinceEpoch >= expMillis;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  void _handleUnauthorized(String path) {
    if (path == ApiConstants.login) return;
    if (!isAuthenticated) return;
    clearSession();
    AppNavigator.key.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }

  Future<Map<String, dynamic>> get(String path) => _request('GET', path);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _request('POST', path, body: body);

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _request('PUT', path, body: body);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) =>
      _request('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _request('DELETE', path);

  Future<Map<String, dynamic>> uploadMultipart(
    String path, {
    required String filePath,
    String resourceType = 'general',
  }) async {
    final File file = File(filePath);
    if (!await file.exists()) {
      throw const ApiException('File yang dipilih tidak ditemukan di perangkat.');
    }

    final Uri uri = Uri.parse('${ApiConstants.baseUrl}$path');
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    final String boundary =
        '----LinguaLoopBoundary${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(9999)}';

    try {
      final HttpClientRequest request =
          await client.postUrl(uri).timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary',
      );
      if (_token != null && _token!.isNotEmpty) {
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $_token',
        );
      }

      final String fileName = file.uri.pathSegments.isNotEmpty
          ? file.uri.pathSegments.last
          : 'upload_file';
      final List<int> fileBytes = await file.readAsBytes();

      final List<int> payload = <int>[
        ...utf8.encode('--$boundary\r\n'),
        ...utf8.encode(
          'Content-Disposition: form-data; name="resource_type"\r\n\r\n',
        ),
        ...utf8.encode('$resourceType\r\n'),
        ...utf8.encode('--$boundary\r\n'),
        ...utf8.encode(
          'Content-Disposition: form-data; name="file"; filename="$fileName"\r\n',
        ),
        ...utf8.encode('Content-Type: application/octet-stream\r\n\r\n'),
        ...fileBytes,
        ...utf8.encode('\r\n--$boundary--\r\n'),
      ];

      request.contentLength = payload.length;
      request.add(payload);

      final HttpClientResponse response =
          await request.close().timeout(const Duration(seconds: 20));
      final String rawBody = await utf8.decodeStream(response);
      final Map<String, dynamic> decoded = _safeDecodeMap(rawBody);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      if (response.statusCode == 401) {
        _handleUnauthorized(path);
      }

      final String serverMsg = (decoded['message'] ?? '').toString().trim();
      throw ApiException(
        serverMsg.isNotEmpty
            ? serverMsg
            : 'Gagal mengunggah file (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server saat mengunggah file.',
      );
    } on TimeoutException {
      throw const ApiException('Waktu unggah file habis. Silakan coba lagi.');
    } catch (_) {
      throw const ApiException('Terjadi kesalahan saat mengunggah file.');
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final Uri uri = Uri.parse('${ApiConstants.baseUrl}$path');
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);

    try {
      final HttpClientRequest request =
          await client.openUrl(method, uri).timeout(const Duration(seconds: 10));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );

      if (_token != null && _token!.isNotEmpty) {
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $_token',
        );
      }

      if (body != null) {
        final List<int> encoded = utf8.encode(jsonEncode(body));
        request.contentLength = encoded.length;
        request.add(encoded);
      }

      final HttpClientResponse response =
          await request.close().timeout(const Duration(seconds: 10));
      final String rawBody = await utf8.decodeStream(response);
      final Map<String, dynamic> decoded = _safeDecodeMap(rawBody);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
      }

      if (response.statusCode == 401) {
        _handleUnauthorized(path);
      }

      final String serverMsg = (decoded['message'] ?? '').toString().trim();
      throw ApiException(
        serverMsg.isNotEmpty
            ? serverMsg
            : 'Permintaan gagal (${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda dan coba lagi.',
      );
    } on HandshakeException {
      throw const ApiException(
        'Gagal verifikasi keamanan HTTPS (SSL/TLS) ke server.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Waktu koneksi habis. Periksa jaringan atau server backend Anda.',
      );
    } catch (e) {
      throw ApiException('Terjadi kesalahan saat menghubungi server: $e');
    } finally {
      client.close(force: true);
    }
  }

  Map<String, dynamic> _safeDecodeMap(String raw) {
    if (raw.trim().isEmpty) return <String, dynamic>{};
    try {
      final Object? parsed = jsonDecode(raw);
      if (parsed is Map<String, dynamic>) return parsed;
    } catch (_) {
      // Abaikan jika respons bukan JSON valid
    }
    return <String, dynamic>{};
  }
}
