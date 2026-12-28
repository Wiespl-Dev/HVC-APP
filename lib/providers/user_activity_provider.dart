import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/activity_model.dart';
import 'auth_provider.dart';

class UserActivityProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  List<ActivityModel> _all = [];
  String? _userId; // whose activity is held
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  int _generation = 0; // only the newest load is used

  UserActivityProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<ActivityModel> get all => _all;
  String? get userId => _userId;
  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;

  void _clear() {
    _generation++;
    _all = [];
    _userId = null;
    _loading = false;
    _loaded = false;
    _error = null;
  }

  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _clear();
    notifyListeners();
  }

  Future<void> loadActivity(String userId) async {
    final user = _auth.user;
    if (user == null) return;
    // A SystemUser can only ever see their own activity.
    if (user['type'] == 'SystemUser' && userId != '${user['id']}') return;

    if (userId != _userId) _clear(); // never show another user's list
    final generation = ++_generation;
    final site = '${user['site_id'] ?? ''}'.trim();
    _userId = userId;
    _loading = true;
    _error = null;
    notifyListeners();

    List<ActivityModel>? result;
    String? error;
    if (site.isEmpty || site == 'null') {
      error = 'No hospital site is linked to this account.';
    } else {
      try {
        final res = await http
            .get(Uri.parse('$_baseUrl/user-request-list/$site/$userId'),
                headers: _auth.authHeaders)
            .timeout(const Duration(seconds: 30));
        if (generation != _generation) return;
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
              .map((e) => ActivityModel.fromJson(e as Map<String, dynamic>))
              .toList()
            ..sort((a, b) =>
                (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
        } else if (res.body.contains('No data available')) {
          result = [];
        } else {
          error = data['msg']?.toString() ?? 'Could not load activity.';
        }
      } on TimeoutException {
        error = 'The server took too long. Please try again.';
      } on http.ClientException {
        error = 'No internet connection. Please try again.';
      } catch (_) {
        error = 'Something went wrong. Please try again.';
      }
    }

    if (generation != _generation) return;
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