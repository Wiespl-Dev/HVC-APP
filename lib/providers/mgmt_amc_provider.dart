import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/amc_model.dart';
import 'auth_provider.dart';

// Only id and name are read. The other fields are private.
typedef Hospital = ({String id, String name, bool isPlc});

class _ApiError implements Exception {
  final String message;
  const _ApiError(this.message);
}

class MgmtAmcProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  List<Hospital>? _hospitals;
  String? _error;

  MgmtAmcProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<Hospital>? get hospitals => _hospitals;
  String? get error => _error;

  // Logout or a new login: forget the hospitals.
  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _hospitals = null;
    _error = null;
    notifyListeners();
  }

  Future<List<dynamic>> _list(String path, String listName) async {
    final key = _authKey;
    final res = await http
        .get(Uri.parse('$_baseUrl/$path'), headers: _auth.authHeaders)
        .timeout(const Duration(seconds: 60));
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
      throw _ApiError(data['msg']?.toString() ?? 'Could not load data.');
    }
    return data[listName] as List;
  }

  static String message(Object e) {
    if (e is _ApiError) return e.message;
    if (e is TimeoutException) {
      return 'The server took too long. Please try again.';
    }
    if (e is http.ClientException) {
      return 'No internet connection. Please try again.';
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> loadHospitals() async {
    if (_auth.user?['type'] != 'Management') return;
    final key = _authKey;
    _error = null;
    notifyListeners();

    try {
      final lists = await Future.wait([
        _list('plc-site-list', 'results'),
        _list('non-plc-site-list', 'results'),
      ]);
      if (key != _authKey) return;
      _hospitals = [
        for (final (index, isPlc) in [(0, true), (1, false)])
          for (final item in lists[index])
            (
              id: '${item['id']}',
              name: '${item['hospital_name'] ?? ''}'.trim(),
              isPlc: isPlc,
            ),
      ]..sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } catch (e) {
      if (key != _authKey) return;
      _error = message(e);
    }
    notifyListeners();
  }

  /// Contracts of one hospital. Active first. Throws if it cannot load.
  Future<List<AmcModel>> contracts(Hospital hospital) async {
    final path = hospital.isPlc ? 'plc-site-amcs' : 'non-plc-site-amcs';
    final items = await _list(
        '$path/${Uri.encodeComponent(hospital.id)}', 'result');
    int rank(AmcModel a) => switch (a.isActive) {
          true => 0,
          false => 1,
          null => 2,
        };
    return items
        .map((e) => AmcModel.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}