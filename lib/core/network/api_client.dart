import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import '../constants/api_constants.dart';
import '../state/app_session_store.dart';
import '../../models/user_model.dart';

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

  String? _token;
  UserModel? _currentUser;

  String? get token => _token;
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  void setSession({required String token, required UserModel user}) {
    _token = token;
    _currentUser = user;
    AppSessionStore.instance.setUser(user);
  }

  void clearSession() {
    _token = null;
    _currentUser = null;
    AppSessionStore.instance.reset();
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
        request.add(utf8.encode(jsonEncode(body)));
      }

      final HttpClientResponse response =
          await request.close().timeout(const Duration(seconds: 10));
      final String rawBody = await utf8.decodeStream(response);
      final Map<String, dynamic> decoded = _safeDecodeMap(rawBody);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return decoded;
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
        'Tidak dapat terhubung ke server. Pastikan backend aktif dan jalankan adb reverse tcp:8080 tcp:8080.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Waktu koneksi habis. Periksa jaringan atau server backend Anda.',
      );
    } catch (_) {
      throw const ApiException('Terjadi kesalahan saat menghubungi server.');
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
