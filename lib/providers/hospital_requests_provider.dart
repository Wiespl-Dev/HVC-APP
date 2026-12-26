import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/fault_request_model.dart';
import '../models/system_model.dart';
import 'auth_provider.dart';
import 'systems_provider.dart';

class _ApiError implements Exception {
  final String message;
  const _ApiError(this.message);
}

class HospitalRequestsProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';
  static const _timeout = Duration(seconds: 30);

  final AuthProvider _auth;
  String? _authKey;

  List<FaultRequest> _all = [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  int _generation = 0; // only the newest load is used

  HospitalRequestsProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;

  /// SystemUser sees only the problems of their own systems.
  List<FaultRequest> visibleFor(SystemsProvider systems) {
    if (_auth.user?['type'] != 'SystemUser') return _all;
    final ids = systems.all.map((s) => s.id).toSet();
    return _all.where((r) => ids.contains(r.systemId)).toList();
  }

  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _generation++;
    _all = [];
    _loading = false;
    _loaded = false;
    _error = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final key = _authKey;
    final res = await http
        .get(Uri.parse('$_baseUrl/$path'), headers: _auth.authHeaders)
        .timeout(_timeout);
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
      throw _ApiError(data['msg']?.toString() ?? 'Could not load data.');
    }
    return data;
  }

  String _message(Object e) {
    if (e is _ApiError) return e.message;
    if (e is TimeoutException) {
      return 'The server took too long. Please try again.';
    }
    if (e is http.ClientException) {
      return 'No internet connection. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }

  Future<List<FaultRequest>> _list(
      String path, String listName, bool isPlc) async {
    final data = await _get(path);
    final results = data['results'] as Map<String, dynamic>;
    return (results[listName] as List)
        .map((item) => FaultRequest.fromJson(
              item as Map<String, dynamic>,
              isPlc: isPlc,
            ))
        .toList();
  }

  Future<void> loadRequests() async {
    final user = _auth.user;
    if (user == null) return;
    final generation = ++_generation;
    final site = '${user['site_id'] ?? ''}'.trim();

    _loading = true;
    _error = null;
    notifyListeners();

    List<FaultRequest>? result;
    String? error;
    // Without site_id the server returns every hospital, so never call then.
    if (site.isEmpty || site == 'null') {
      error = 'No hospital site is linked to this account.';
    } else {
      try {
        final query = 'site_id=${Uri.encodeQueryComponent(site)}';
        final lists = await Future.wait([
          _list('plc-service-error-list?$query',
              'system_or_client_generated', true),
          _list('non-plc-service-error-list?$query', 'admin_generated', false),
        ]);
        final oldest = DateTime(1970);
        result = [...lists[0], ...lists[1]]..sort((a, b) =>
            (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
      } catch (e) {
        error = _message(e);
      }
    }

    if (generation != _generation) return;
    if (result != null) _all = result;
    _error = error;
    _loading = false;
    _loaded = true;
    notifyListeners();
  }

  /// Throws a message if the list cannot be loaded.
  Future<List<ProblemOption>> fetchProblems() async {
    try {
      final data = await _get('error-list');
      return (data['error_list'] as List)
          .map((e) => ProblemOption(
                id: int.parse('${e['id']}'),
                name: '${e['error']}',
              ))
          .toList();
    } catch (e) {
      throw _message(e);
    }
  }

  /// Returns null when sent, or a message to show.
  Future<String?> sendReport({
    required SystemModel system,
    required int errorId,
    required String comment,
  }) async {
    const failed = 'Could not send. Please try again.';
    const unsure = 'We are not sure it was sent. '
        'Check the Requests page before you send again.';
    final user = _auth.user;
    if (user == null) return failed;
    final key = _authKey;
    final path = system.isPlc
        ? 'plc-fault/generated-by-client'
        : 'non-plc-fault/store';

    try {
      final res = await http
          .post(
            Uri.parse('$_baseUrl/$path'),
            headers: _auth.authHeaders,
            body: jsonEncode({
              'site': user['site_id'],
              'system': int.tryParse(system.id) ?? system.id,
              'error': errorId,
              'comment': comment,
              'created_by': user['id'],
            }),
          )
          .timeout(_timeout);
      if (res.statusCode == 401) {
        if (key == _authKey) await _auth.clearSession();
        return 'Please sign in again.';
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data['status'] == 401) {
        if (key == _authKey) await _auth.clearSession();
        return 'Please sign in again.';
      }
      if (res.statusCode == 422) {
        final errors = data['errors'] as Map<String, dynamic>;
        return (errors.values.first as List).first.toString();
      }
      if (res.statusCode == 200 && data['status'] == 200) return null;
      return failed;
    } on TimeoutException {
      return unsure;
    } on http.ClientException {
      return 'Connection problem. '
          'Check the Requests page before you send again.';
    } catch (_) {
      return unsure; // the server may have saved it before the bad reply
    }
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}