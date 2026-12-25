import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/system_model.dart';
import 'auth_provider.dart';

class SystemsProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  List<SystemModel> _all = [];
  String _filter = 'All'; // All | PLC | Non-PLC
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  Future<void>? _pending;

  SystemsProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<SystemModel> get all => _all;
  String get filter => _filter;
  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;
  int get total => _all.length;
  int get runningCount => _all.where((s) => s.isOn).length;

  List<SystemModel> get filtered => switch (_filter) {
        'PLC' => _all.where((s) => s.isPlc).toList(),
        'Non-PLC' => _all.where((s) => !s.isPlc).toList(),
        _ => _all,
      };

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  SystemModel? byId(String? id) {
    for (final system in _all) {
      if (system.id == id) return system;
    }
    return null;
  }

  // Logout or a new login: forget the old hospital's systems.
  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _all = [];
    _filter = 'All';
    _loading = false;
    _loaded = false;
    _error = null;
    _pending = null;
    notifyListeners();
  }

  Future<void> loadSystems() {
    return _pending ??= _fetch().whenComplete(() {
      _pending = null;
    });
  }

  Future<void> _fetch() async {
    final user = _auth.user;
    if (user == null) return;
    final key = _authKey;
    final isUser = user['type'] == 'User';
    final path = isUser
        ? 'systems/${user['site_id']}'
        : 'user-system-list/${user['id']}';

    _loading = true;
    _error = null;
    notifyListeners();

    List<SystemModel>? result;
    String? error;
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/$path'), headers: _auth.authHeaders)
          .timeout(const Duration(seconds: 30));
      if (key != _authKey) return; // user changed while waiting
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
        result = (data['results'] as List)
            .map((item) => SystemModel.fromJson(
                  item as Map<String, dynamic>,
                  userIsPlc: isUser ? user['is_plc'] : null,
                ))
            .toList();
      } else {
        error = data['msg']?.toString() ?? 'Could not load systems.';
      }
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