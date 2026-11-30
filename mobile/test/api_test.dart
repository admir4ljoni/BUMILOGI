import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:guru/api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// An Api whose every request gets this answer.
Api apiAnswering(Future<http.Response> Function(http.Request request) answer) =>
    Api('http://test', client: MockClient(answer));

Future<String> failureOf(Future<dynamic> call) async {
  try {
    await call;
  } on ApiException catch (e) {
    return e.message;
  }
  fail('expected an ApiException');
}

void main() {
  group('errorMessage', () {
    test('shows the API\'s own Indonesian {error} as is', () {
      expect(errorMessage(400, '{"error":"Level ini sudah diberikan ke kelas ini."}'),
          'Level ini sudah diberikan ke kelas ini.');
    });

    test('maps Better Auth codes to Indonesian', () {
      expect(errorMessage(401, '{"message":"Invalid email or password","code":"INVALID_EMAIL_OR_PASSWORD"}'),
          'Email atau kata sandi salah.');
      expect(errorMessage(422, '{"code":"USER_ALREADY_EXISTS_USE_ANOTHER_EMAIL"}'),
          'Email ini sudah terdaftar. Silakan masuk.');
      expect(errorMessage(400, '{"code":"PASSWORD_TOO_SHORT"}'), 'Kata sandi minimal 8 karakter.');
    });

    test('falls back to a general message for unknown codes and non-JSON bodies', () {
      expect(errorMessage(400, '{"code":"SOMETHING_NEW"}'), unknownErrorMessage);
      expect(errorMessage(502, '<html>Bad gateway</html>'), unknownErrorMessage);
      expect(errorMessage(500, ''), unknownErrorMessage);
    });

    test('says to wait when rate limited', () {
      expect(errorMessage(429, ''), contains('Tunggu sebentar'));
    });
  });

  group('Api', () {
    test('sends the bearer token and JSON body, returns decoded JSON', () async {
      late http.Request sent;
      final api = apiAnswering((request) async {
        sent = request;
        return http.Response('{"id":1}', 201);
      })..token = 'abc';
      expect(await api.post('/api/v1/classrooms', {'name': 'TK A'}), {'id': 1});
      expect(sent.headers['authorization'], 'Bearer abc');
      expect(sent.headers['content-type'], startsWith('application/json'));
      expect(sent.body, '{"name":"TK A"}');
    });

    test('returns null for an empty 204', () async {
      final api = apiAnswering((_) async => http.Response('', 204));
      expect(await api.delete('/api/v1/students/1'), isNull);
    });

    test('a download returns the raw bytes and the server\'s filename', () async {
      final csv = http.Response.bytes(
        [0xEF, 0xBB, 0xBF, ...'student\r\n'.codeUnits],
        200,
        headers: {'content-disposition': 'attachment; filename="bumilogi-kelas-3-2026-12-09.csv"'},
      );
      final file = await apiAnswering((_) async => csv).download('/x', fallbackName: 'kelas.csv');
      expect(file.filename, 'bumilogi-kelas-3-2026-12-09.csv');
      expect(file.bytes.take(3), [0xEF, 0xBB, 0xBF]); // the BOM survives, so Excel reads UTF-8
      final unnamed = await apiAnswering((_) async => http.Response('a', 200)).download('/x', fallbackName: 'kelas.csv');
      expect(unnamed.filename, 'kelas.csv');
    });

    test('no connection and timeouts become one Indonesian message', () async {
      final offline = apiAnswering((_) async => throw const SocketException('down'));
      expect(await failureOf(offline.get('/x')), noConnectionMessage);
      final slow = apiAnswering((_) async => throw TimeoutException('slow'));
      expect(await failureOf(slow.get('/x')), noConnectionMessage);
    });

    test('a 401 while signed in ends the session', () async {
      var ended = false;
      final api = apiAnswering((_) async => http.Response('{"error":"Silakan masuk dulu"}', 401))
        ..token = 'old'
        ..onSessionEnded = () => ended = true;
      expect(await failureOf(api.get('/api/v1/classrooms')), sessionEndedMessage);
      expect(ended, isTrue);
    });

    test('a 401 at sign-in (no token) is a wrong password, not an ended session', () async {
      var ended = false;
      final api = apiAnswering((_) async => http.Response('{"code":"INVALID_EMAIL_OR_PASSWORD"}', 401))
        ..onSessionEnded = () => ended = true;
      expect(await failureOf(api.post('/api/auth/sign-in/email', {})), 'Email atau kata sandi salah.');
      expect(ended, isFalse);
    });
  });
}
