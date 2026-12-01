// Every call to the server goes through Api: the bearer token, a 15 s timeout, and errors turned
// into one ApiException with an Indonesian message the screen can show as is.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

const noConnectionMessage = 'Tidak ada koneksi. Periksa internet, lalu coba lagi.';
const sessionEndedMessage = 'Sesi berakhir, silakan masuk lagi.';
const unknownErrorMessage = 'Terjadi kesalahan. Coba lagi.';

// Better Auth (/api/auth/*) answers in English as {message, code}; /api/v1/* already sends {error} in Indonesian.
const _betterAuthMessages = {
  'INVALID_EMAIL_OR_PASSWORD': 'Email atau kata sandi salah.',
  'USER_ALREADY_EXISTS_USE_ANOTHER_EMAIL': 'Email ini sudah terdaftar. Silakan masuk.',
  'USER_ALREADY_EXISTS': 'Email ini sudah terdaftar. Silakan masuk.',
  'PASSWORD_TOO_SHORT': 'Kata sandi minimal 8 karakter.',
  'PASSWORD_TOO_LONG': 'Kata sandi terlalu panjang.',
  'INVALID_EMAIL': 'Alamat email tidak valid.',
};

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

// The Indonesian message for a failed response.
String errorMessage(int status, String body) {
  if (status == 429) return 'Terlalu banyak percobaan. Tunggu sebentar, lalu coba lagi.';
  try {
    final data = jsonDecode(body);
    if (data is Map) {
      if (data['error'] is String) return data['error'] as String;
      final known = _betterAuthMessages[data['code']];
      if (known != null) return known;
    }
  } on FormatException {
    // Not JSON (e.g. an HTML error page from a proxy): fall through to the general message.
  }
  return unknownErrorMessage;
}

class Api {
  Api(this.baseUrl, {http.Client? client}) : _client = client ?? http.Client();

  final String baseUrl;
  // One client for the app's lifetime, so connections are reused.
  final http.Client _client;
  static const timeout = Duration(seconds: 15);

  String? token;
  // Called when the server says our token is no longer valid (any 401 while signed in).
  void Function()? onSessionEnded;

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body ?? const {});
  Future<dynamic> put(String path, Object body) => _send('PUT', path, body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  // A file download (the CSV export): its bytes and the filename from content-disposition.
  Future<({Uint8List bytes, String filename})> download(String path, {required String fallbackName}) async {
    final response = await _request('GET', path);
    final match = RegExp(r'filename="([^"]+)"').firstMatch(response.headers['content-disposition'] ?? '');
    return (bytes: response.bodyBytes, filename: match?.group(1) ?? fallbackName);
  }

  // Returns the decoded JSON body (null when empty).
  Future<dynamic> _send(String method, String path, [Object? body]) async {
    final text = utf8.decode((await _request(method, path, body)).bodyBytes);
    if (text.isEmpty) return null;
    return jsonDecode(text);
  }

  // Sends the request; a failed one becomes an ApiException.
  Future<http.Response> _request(String method, String path, [Object? body]) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'));
    request.headers['accept'] = 'application/json';
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client.send(request).then(http.Response.fromStream).timeout(timeout);
    } on TimeoutException {
      throw ApiException(noConnectionMessage);
    } on SocketException {
      throw ApiException(noConnectionMessage);
    } on http.ClientException {
      throw ApiException(noConnectionMessage);
    }

    // A 401 without a token is just a wrong password at sign-in, not an ended session.
    if (response.statusCode == 401 && token != null) {
      onSessionEnded?.call();
      throw ApiException(sessionEndedMessage);
    }
    if (response.statusCode >= 400) {
      throw ApiException(errorMessage(response.statusCode, utf8.decode(response.bodyBytes)));
    }
    return response;
  }
}
