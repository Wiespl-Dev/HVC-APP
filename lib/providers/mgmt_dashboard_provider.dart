import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'auth_provider.dart';

class _ApiError implements Exception {
  final String message;
  const _ApiError(this.message);
}

class MgmtDashboardProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';
  static const _paths = [
    'plc-fault-count/status-wise',
    'client-generated/plc-fault-count/status-wise',
    'non-plc-fault-count/status-wise',
    'plc-general-request-count/status-wise',
    'non-plc-general-request-count/status-wise',
  ];

  final AuthProvider _auth;
  String? _authKey;

  List<Map<String, dynamic>> _counts = []; // same order as _paths
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  Future<void>? _pending;

  MgmtDashboardProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<Map<String, dynamic>> get counts => _counts;
  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;

  // Logout or a new login: forget the old numbers.
  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _counts = [];
    _loading = false;
    _loaded = false;
    _error = null;
    _pending = null;
    notifyListeners();
  }

  Future<void> loadCounts() {
    return _pending ??= _fetch().whenComplete(() {
      _pending = null;
    });
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final key = _authKey;
    final res = await http
        .get(Uri.parse('$_baseUrl/$path'), headers: _auth.authHeaders)
        .timeout(const Duration(seconds: 30));
    if (res.statusCode == 401) {
      if (key == _authKey) await _auth.clearSession();
      throw const _ApiError('Please sign in again.');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data['status'] == 401) {
      if (key == _authKey) await _auth.clearSession();
      throw const _ApiError('Please sign in again.');
    }
    if (res.statusCode != 200 || data['status'] != 200) {
      throw _ApiError(data['msg']?.toString() ?? 'Could not load numbers.');
    }
    return data['results'] as Map<String, dynamic>;
  }

  Future<void> _fetch() async {
    if (_auth.user?['type'] != 'Management') return;
    final key = _authKey;

    _loading = true;
    _error = null;
    notifyListeners();

    List<Map<String, dynamic>>? result;
    String? error;
    try {
      result = await Future.wait(_paths.map(_get));
    } on _ApiError catch (e) {
      error = e.message;
    } on TimeoutException {
      error = 'The server took too long. Please try again.';
    } on http.ClientException {
      error = 'No internet connection. Please try again.';
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }

    if (key != _authKey) return;
    if (result != null) _counts = result;
    _error = error;
    _loading = false;
    _loaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}