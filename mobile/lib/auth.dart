// Who is signed in. The token lives in Android's secure storage so the app opens straight into
// Kelas saya; the session is checked with the server in the background.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'api.dart';

class AuthState extends ChangeNotifier {
  AuthState(this.api) {
    api.onSessionEnded = () => _signOutLocally(sessionEndedMessage);
  }

  final Api api;
  static const _storage = FlutterSecureStorage();

  // {id, name, email, ...} from Better Auth; null before the first sign-in on this phone.
  Map<String, dynamic>? user;
  // Why the teacher was sent back to Masuk (shown there once), e.g. an expired session.
  String? signedOutReason;

  bool get signedIn => api.token != null;

  // At startup, before the first frame.
  Future<void> load() async {
    api.token = await _storage.read(key: 'token');
    final savedUser = await _storage.read(key: 'user');
    if (savedUser != null) user = jsonDecode(savedUser) as Map<String, dynamic>;
  }

  // In the background after startup: a dead token sends the teacher to Masuk.
  // Being offline is fine; the next request will try again.
  Future<void> checkSession() async {
    try {
      final data = await api.get('/api/auth/get-session');
      if (data == null) {
        await _signOutLocally(sessionEndedMessage);
      } else {
        await _saveUser((data as Map<String, dynamic>)['user'] as Map<String, dynamic>);
        notifyListeners();
      }
    } on ApiException {
      // No connection, or the 401 handler already signed out.
    }
  }

  Future<void> signIn(String email, String password) async {
    final data = await api.post('/api/auth/sign-in/email', {'email': email, 'password': password});
    await _signedIn(data as Map<String, dynamic>);
  }

  Future<void> signUp(String name, String email, String password) async {
    final data = await api.post('/api/auth/sign-up/email', {'name': name, 'email': email, 'password': password});
    await _signedIn(data as Map<String, dynamic>);
  }

  // Always succeeds for a well-formed email (the server doesn't say whether the account exists).
  Future<void> requestPasswordReset(String email) async {
    await api.post('/api/auth/request-password-reset', {'email': email});
  }

  // Signs out on the phone right away; the server call goes out with the old token meanwhile.
  Future<void> signOut() async {
    final request = api.post('/api/auth/sign-out');
    await _signOutLocally(null);
    try {
      await request;
    } on ApiException {
      // Offline: the session expires on the server by itself.
    }
  }

  Future<void> _signedIn(Map<String, dynamic> data) async {
    api.token = data['token'] as String;
    signedOutReason = null;
    await _storage.write(key: 'token', value: api.token);
    await _saveUser(data['user'] as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> _saveUser(Map<String, dynamic> newUser) async {
    user = newUser;
    await _storage.write(key: 'user', value: jsonEncode(newUser));
  }

  Future<void> _signOutLocally(String? reason) async {
    if (!signedIn) return;
    api.token = null;
    user = null;
    signedOutReason = reason;
    notifyListeners();
    await _storage.deleteAll();
  }
}

// Form checks shared by Masuk, Daftar and Lupa kata sandi. The server checks again.
String? validateEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Isi email Anda.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) return 'Alamat email tidak valid.';
  return null;
}

String? validatePassword(String? value) => (value ?? '').isEmpty ? 'Isi kata sandi Anda.' : null;

String? validateNewPassword(String? value) =>
    (value ?? '').length < 8 ? 'Kata sandi minimal 8 karakter.' : null;
