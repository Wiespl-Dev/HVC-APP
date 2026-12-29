import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/fault_request_model.dart';
import 'auth_provider.dart';

class _ApiError implements Exception {
  final String message;
  const _ApiError(this.message);
}

class TechHistoryProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  List<FaultRequest> _all = [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  Future<void>? _pending;

  TechHistoryProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<FaultRequest> get all => _all;
  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;

  // Logout or a new login: forget the old technician's history.
  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _all = [];
    _loading = false;
    _loaded = false;
    _error = null;
    _pending = null;
    notifyListeners();
  }

  Future<void> loadHistory() {
    return _pending ??= _fetch().whenComplete(() {
      _pending = null;
    });
  }

  /// One call for PLC (1) or Non-PLC (0).
  Future<List<FaultRequest>> _list(Object userId, int isPlc) async {
    final key = _authKey;
    final res = await http
        .get(
            Uri.parse(
                '$_baseUrl/technician-history/$userId?is_plc=$isPlc'),
            headers: _auth.authHeaders)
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
    if (res.body.contains('No data available')) return [];
    if (res.statusCode != 200 || data['status'] != 200) {
      throw _ApiError(data['msg']?.toString() ?? 'Could not load history.');
    }

    // The list a job comes in decides its status.
    List<FaultRequest> read(String name, Map<String, Object> status) =>
        (data[name] as List)
            .map((e) => FaultRequest.fromJson(
                  {...e as Map<String, dynamic>, ...status},
                  isPlc: isPlc == 1,
                ))
            .toList();

    return [
      ...read('completed', {'progress_status': 3}),
      ...read('rejected', {'progress_status': 0, 'accepted_status': 2}),
    ];
  }

  Future<void> _fetch() async {
    final user = _auth.user;
    if (user == null || user['type'] != 'Technician') return;
    final key = _authKey;

    _loading = true;
    _error = null;
    notifyListeners();

    List<FaultRequest>? result;
    String? error;
    try {
      // If one call fails, the error is shown, not half of the list.
      final lists = await Future.wait([
        _list(user['id'], 1),
        _list(user['id'], 0),
      ]);
      final oldest = DateTime(1970);
      result = [...lists[0], ...lists[1]]..sort((a, b) =>
          (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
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
    if (result != null) _all = result;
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