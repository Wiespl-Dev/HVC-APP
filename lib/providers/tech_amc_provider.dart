import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/amc_service_model.dart';
import 'auth_provider.dart';

class TechAmcProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  List<AmcServiceModel> _all = [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;
  Future<void>? _pending;

  TechAmcProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<AmcServiceModel> get all => _all;
  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;

  AmcServiceModel? byId(String id) {
    for (final service in _all) {
      if (service.id == id) return service;
    }
    return null;
  }

  // Logout or a new login: forget the old technician's services.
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

  Future<void> loadServices() {
    return _pending ??= _fetch().whenComplete(() {
      _pending = null;
    });
  }

  Future<void> _fetch() async {
    final user = _auth.user;
    if (user == null || user['type'] != 'Technician') return;
    final key = _authKey;

    _loading = true;
    _error = null;
    notifyListeners();

    List<AmcServiceModel>? result;
    String? error;
    try {
      final res = await http
          .get(Uri.parse('$_baseUrl/service-list/${user['id']}'),
              headers: _auth.authHeaders)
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
            .map((e) => AmcServiceModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (res.body.contains('No data available')) {
        result = [];
      } else {
        error = data['msg']?.toString() ?? 'Could not load services.';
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