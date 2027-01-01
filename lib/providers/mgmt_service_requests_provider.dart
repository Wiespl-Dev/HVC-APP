import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/fault_request_model.dart';
import 'auth_provider.dart';

enum FaultSource {
  plc('PLC system', 'plc-fault-list'),
  hospital('Hospital', 'plc-fault-list/client-generated'),
  nonPlc('Non-PLC', 'non-plc-fault-list');

  final String label;
  final String path;
  const FaultSource(this.label, this.path);
}

class MgmtServiceRequestsProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  // Each list is kept separately and loaded only when opened.
  final Map<FaultSource, List<FaultRequest>> _lists = {};
  final Map<FaultSource, String> _errors = {};
  final Map<FaultSource, Future<void>> _pending = {};

  MgmtServiceRequestsProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  /// null means it has not been loaded yet.
  List<FaultRequest>? list(FaultSource source) => _lists[source];
  String? error(FaultSource source) => _errors[source];

  // Logout or a new login: forget all lists.
  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _lists.clear();
    _errors.clear();
    _pending.clear();
    notifyListeners();
  }

  Future<void> load(FaultSource source) {
    return _pending[source] ??= _fetch(source).whenComplete(() {
      _pending.remove(source);
    });
  }

  Future<void> _fetch(FaultSource source) async {
    if (_auth.user?['type'] != 'Management') return;
    final key = _authKey;
    _errors.remove(source);
    notifyListeners();

    List<FaultRequest>? result;
    String? error;
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/${source.path}'),
              headers: _auth.authHeaders)
          .timeout(const Duration(seconds: 60));
      if (key != _authKey) return;
      if (res.statusCode == 401) {
        await _auth.clearSession();
        return;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data['status'] == 401) {
        await _auth.clearSession();
        return;
      }
      if (res.statusCode == 200 && data['status'] == 200) {
        final oldest = DateTime(1970);
        result = (data['results'] as List)
            .map((e) => FaultRequest.fromJson(
                  e as Map<String, dynamic>,
                  isPlc: source != FaultSource.nonPlc,
                ))
            .toList()
          ..sort((a, b) =>
              (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
      } else if (res.body.contains('No data available')) {
        result = [];
      } else {
        error = data['msg']?.toString() ?? 'Could not load requests.';
      }
    } on TimeoutException {
      error = 'The server took too long. Please try again.';
    } on http.ClientException {
      error = 'No internet connection. Please try again.';
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }

    if (key != _authKey) return;
    if (result != null) _lists[source] = result;
    if (error != null) _errors[source] = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}