import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';
  static const _storage = FlutterSecureStorage();
  static const _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  String? _token;
  Map<String, dynamic>? _user;

  Map<String, dynamic>? get user => _user;
  String? get role => _roleFor(_user?['type']);
  bool get isSignedIn => _token != null && role != null;

  /// Headers for every API call after login.
  Map<String, String> get authHeaders => {
        ..._jsonHeaders,
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // The guide lists no management type: Admin and SubAdmin cannot log in.
  static String? _roleFor(Object? type) => switch (type) {
        'User' || 'SystemUser' => 'hospital',
        'Technician' => 'tech',
        _ => null,
      };

  /// Restores a saved session. Call once before runApp.
  Future<void> load() async {
    try {
      final token = await _storage.read(key: 'token');
      final user = await _storage.read(key: 'user');
      if (token != null && user != null) {
        _user = jsonDecode(user) as Map<String, dynamic>;
        _token = token;
      }
    } catch (_) {
      await clearSession(); // unreadable data: start signed out
    }
  }

  /// Returns null on success, or a message to show.
  Future<String?> login(String email, String password) async {
    email = email.trim();
    if (email.isEmpty || password.isEmpty) {
      return 'Please enter email and password';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Please enter a valid email';
    }
    return _post('login', {'email': email, 'password': password}, (data) async {
      final token = data['token'] as String;
      final user = data['user'] as Map<String, dynamic>;
      if (_roleFor(user['type']) == null) {
        return 'This account type is not supported in the app';
      }
      await _storage.write(key: 'token', value: token);
      await _storage.write(key: 'user', value: jsonEncode(user));
      _token = token;
      _user = user;
      notifyListeners();
      return null;
    });
  }

  /// Returns null when the reset email was sent, or a message to show.
  Future<String?> forgotPassword(String email) => _post(
        'forget-password-link',
        {'email': email.trim()},
        (_) async => null,
      );

  Future<void> logout() async {
    final token = _token;
    if (token != null) {
      try {
        await http
            .post(Uri.parse('$_baseUrl/logout/$token'), headers: authHeaders)
            .timeout(const Duration(seconds: 10));
      } catch (_) {
        // Sign out on the phone even if the server cannot be reached.
      }
    }
    await clearSession();
  }

  /// Also call this when any API replies with HTTP 401.
  Future<void> clearSession() async {
    _token = null;
    _user = null;
    notifyListeners();
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'user');
  }

  Future<String?> _post(
    String path,
    Map<String, String> body,
    Future<String?> Function(Map<String, dynamic>) onSuccess,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/$path'),
            headers: _jsonHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      final data = jsonDecode(res.body) as Map<String, dynamic>;

      if (res.statusCode == 422) {
        final errors = data['errors'] as Map<String, dynamic>;
        return (errors.values.first as List).first.toString();
      }
      // Wrong password still comes back as HTTP 200, so check "status".
      if (res.statusCode == 200 && data['status'] == 200) {
        return await onSuccess(data);
      }
      return data['msg']?.toString() ?? 'Request failed';
    } on TimeoutException {
      return 'The server took too long. Please try again.';
    } on http.ClientException {
      return 'No internet connection. Please try again.';
    } catch (_) {
      return 'Something went wrong. Please try again.';
    }
  }
}