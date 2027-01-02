import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/fault_request_model.dart';
import '../widgets/status_chip.dart';
import 'auth_provider.dart';

// Email is private and not read.
typedef Technician = ({String id, String name, String mobile, bool active});

class _ApiError implements Exception {
  final String message;
  const _ApiError(this.message);
}

class MgmtTeamProvider extends ChangeNotifier {
  static const _baseUrl = 'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  // Technician list
  List<Technician>? _team;
  String? _teamError;

  // Jobs of the one opened technician
  String? _techId;
  List<FaultRequest> _activeJobs = [];
  List<FaultRequest> _history = [];
  String? _jobsError;
  bool _jobsLoaded = false;
  int _generation = 0; // only the newest load is used

  MgmtTeamProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<Technician>? get team => _team;
  String? get teamError => _teamError;
  String? get techId => _techId;
  List<FaultRequest> get activeJobs => _activeJobs;
  List<FaultRequest> get history => _history;
  String? get jobsError => _jobsError;
  bool get jobsLoaded => _jobsLoaded;

  void _clearJobs() {
    _generation++;
    _techId = null;
    _activeJobs = [];
    _history = [];
    _jobsError = null;
    _jobsLoaded = false;
  }

  // Logout or a new login: forget everything.
  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;
    _authKey = key;
    _team = null;
    _teamError = null;
    _clearJobs();
    notifyListeners();
  }

  /// Returns the list called [listName] from one reply.
  Future<List<Map<String, dynamic>>> _lists(
      String path, List<String> listNames) async {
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
    if (res.body.contains('No data available')) {
      return [for (final _ in listNames) <String, dynamic>{'items': []}];
    }
    if (res.statusCode != 200 || data['status'] != 200) {
      throw _ApiError(data['msg']?.toString() ?? 'Could not load data.');
    }
    return [
      for (final name in listNames) {'items': data[name] as List},
    ];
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

  Future<void> loadTeam() async {
    if (_auth.user?['type'] != 'Management') return;
    final key = _authKey;
    _teamError = null;
    notifyListeners();

    try {
      final reply = await _lists('technician', ['results']);
      if (key != _authKey) return;
      _team = (reply[0]['items'] as List).map((e) {
        final json = e as Map<String, dynamic>;
        return (
          id: '${json['id']}',
          name: '${json['name'] ?? ''}'.trim(),
          mobile: '${json['mobile'] ?? ''}'.trim(),
          active: '${json['status']}' == '1',
        );
      }).toList()
        ..sort((a, b) {
          // Active technicians first, then by name.
          if (a.active != b.active) return a.active ? -1 : 1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    } catch (e) {
      if (key != _authKey) return;
      _teamError = _message(e);
    }
    notifyListeners();
  }

  Future<void> loadJobs(String id) async {
    if (_auth.user?['type'] != 'Management') return;
    if (id != _techId) _clearJobs(); // never show the last technician's jobs
    final generation = ++_generation;
    _techId = id;
    // After an error, show loading again and not an empty list.
    if (_jobsError != null) _jobsLoaded = false;
    _jobsError = null;
    notifyListeners();

    final safeId = Uri.encodeComponent(id);
    try {
      final replies = await Future.wait([
        _lists('fault-list/$safeId', ['results']),
        _lists('technician-history/$safeId?is_plc=1',
            ['completed', 'rejected']),
        _lists('technician-history/$safeId?is_plc=0',
            ['completed', 'rejected']),
      ]);
      if (generation != _generation) return;

      List<FaultRequest> read(
        Map<String, dynamic> reply, {
        bool? isPlc,
        Map<String, Object> status = const {},
      }) =>
          (reply['items'] as List).map((e) {
            final json = e as Map<String, dynamic>;
            return FaultRequest.fromJson(
              {...json, ...status},
              isPlc: isPlc ?? '${json['is_plc']}' == '1',
            );
          }).toList();

      final oldest = DateTime(1970);
      int newest(FaultRequest a, FaultRequest b) =>
          (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest);

      _activeJobs = read(replies[0][0])
          .where((j) =>
              j.status == RequestStatus.assigned ||
              j.status == RequestStatus.accepted ||
              j.status == RequestStatus.inProgress ||
              j.status == RequestStatus.onHold)
          .toList()
        ..sort(newest);

      _history = [
        for (final (index, plc) in [(1, true), (2, false)]) ...[
          ...read(replies[index][0],
              isPlc: plc, status: {'progress_status': 3}),
          ...read(replies[index][1],
              isPlc: plc,
              status: {'progress_status': 0, 'accepted_status': 2}),
        ],
      ]..sort(newest);
    } catch (e) {
      if (generation != _generation) return;
      _jobsError = _message(e);
    }
    _jobsLoaded = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}