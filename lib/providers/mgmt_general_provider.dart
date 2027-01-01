import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/activity_model.dart';
import 'auth_provider.dart';

/// request_description is never read: it can contain an MPIN.
typedef GeneralItem = ({ActivityModel info, String siteName});

class MgmtGeneralProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  // The key is true for PLC, false for Non-PLC.
  final Map<bool, List<GeneralItem>> _lists = {};
  final Map<bool, String> _errors = {};
  final Map<bool, Future<void>> _pending = {};

  MgmtGeneralProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  /// null means it has not been loaded yet.
  List<GeneralItem>? list(bool isPlc) => _lists[isPlc];
  String? error(bool isPlc) => _errors[isPlc];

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

  Future<void> load(bool isPlc) {
    return _pending[isPlc] ??= _fetch(isPlc).whenComplete(() {
      _pending.remove(isPlc);
    });
  }

  Future<void> _fetch(bool isPlc) async {
    if (_auth.user?['type'] != 'Management') return;
    final key = _authKey;
    final path = isPlc ? 'plc-request-list' : 'non-plc-request-list';
    _errors.remove(isPlc);
    notifyListeners();

    List<GeneralItem>? result;
    String? error;
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/$path'), headers: _auth.authHeaders)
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
        result = (data['results'] as List).map((e) {
          final json = e as Map<String, dynamic>;
          return (
            info: ActivityModel.fromJson(json),
            siteName: '${json['site_name'] ?? ''}'.trim(),
          );
        }).toList()
          ..sort((a, b) => (b.info.createdAt ?? oldest)
              .compareTo(a.info.createdAt ?? oldest));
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
    if (result != null) _lists[isPlc] = result;
    if (error != null) _errors[isPlc] = error;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}