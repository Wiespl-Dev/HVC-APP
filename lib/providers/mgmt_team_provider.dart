import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/fault_request_model.dart';
import '../widgets/status_chip.dart';
import 'auth_provider.dart';

class ManagementTechnician {
  final String id;
  final String name;
  final String mobile;
  final bool active;

  const ManagementTechnician({
    required this.id,
    required this.name,
    required this.mobile,
    required this.active,
  });

  factory ManagementTechnician.fromJson(Map<String, dynamic> json) {
    final status = int.tryParse('${json['status']}') ?? 0;

    return ManagementTechnician(
      id: '${json['id'] ?? ''}',
      name: (json['name'] ?? '').toString().trim(),
      mobile: (json['mobile'] ?? '').toString().trim(),
      active: status == 1,
    );
  }
}

class _TeamApiError implements Exception {
  final String message;
  const _TeamApiError(this.message);
}

class MgmtTeamProvider extends ChangeNotifier {
  static const String _baseUrl =
      'https://system.server.wiespl.com/api';

  final AuthProvider _auth;
  String? _authKey;

  List<ManagementTechnician>? _technicians;
  String? _teamError;
  bool _teamLoading = false;
  Future<void>? _teamPending;

  String? _selectedId;
  List<FaultRequest> _activeJobs = [];
  List<FaultRequest> _history = [];
  String? _detailError;
  bool _detailLoading = false;
  Future<void>? _detailPending;

  MgmtTeamProvider(this._auth) {
    _authKey = _auth.authHeaders['Authorization'];
    _auth.addListener(_onAuthChanged);
  }

  List<ManagementTechnician>? get technicians => _technicians;
  String? get teamError => _teamError;
  bool get teamLoading => _teamLoading;

  String? get selectedId => _selectedId;
  List<FaultRequest> get activeJobs => _activeJobs;
  List<FaultRequest> get history => _history;
  String? get detailError => _detailError;
  bool get detailLoading => _detailLoading;

  void _onAuthChanged() {
    final key = _auth.authHeaders['Authorization'];
    if (key == _authKey) return;

    _authKey = key;

    _technicians = null;
    _teamError = null;
    _teamLoading = false;
    _teamPending = null;

    _selectedId = null;
    _activeJobs = [];
    _history = [];
    _detailError = null;
    _detailLoading = false;
    _detailPending = null;

    notifyListeners();
  }

  Future<void> loadTechnicians({bool refresh = false}) {
    if (!refresh && _technicians != null) {
      return Future.value();
    }

    return _teamPending ??= _fetchTechnicians().whenComplete(() {
      _teamPending = null;
    });
  }

  Future<void> _fetchTechnicians() async {
    if (_auth.user?['type'] != 'Management') return;

    final key = _authKey;

    _teamLoading = true;
    _teamError = null;
    notifyListeners();

    List<ManagementTechnician>? result;
    String? error;

    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/technician'),
            headers: _auth.authHeaders,
          )
          .timeout(const Duration(seconds: 30));

      if (key != _authKey) return;

      if (response.statusCode == 401) {
        await _auth.clearSession();
        return;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (data['status'] == 401) {
        await _auth.clearSession();
        return;
      }

      if (response.statusCode == 200 && data['status'] == 200) {
        result = (data['results'] as List)
            .map(
              (item) => ManagementTechnician.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList()
          ..sort((a, b) {
            if (a.active != b.active) {
              return a.active ? -1 : 1;
            }
            return a.name.toLowerCase().compareTo(
                  b.name.toLowerCase(),
                );
          });
      } else if (response.body.contains('No data available')) {
        result = [];
      } else {
        error = data['msg']?.toString() ??
            'Could not load technicians.';
      }
    } on TimeoutException {
      error = 'The server took too long. Please try again.';
    } on http.ClientException {
      error = 'No internet connection. Please try again.';
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }

    if (key != _authKey) return;

    if (result != null) {
      _technicians = result;
    }

    _teamError = error;
    _teamLoading = false;
    notifyListeners();
  }

  Future<void> loadTechnicianDetails(
    String technicianId, {
    bool refresh = false,
  }) {
    if (!refresh &&
        _selectedId == technicianId &&
        (_detailLoading ||
            (_detailError == null &&
                _detailPending == null &&
                (_activeJobs.isNotEmpty || _history.isNotEmpty)))) {
      return _detailPending ?? Future.value();
    }

    // Clear old technician's data before loading another technician.
    _selectedId = technicianId;
    _activeJobs = [];
    _history = [];
    _detailError = null;
    _detailLoading = true;

    _detailPending = _fetchDetails(technicianId).whenComplete(() {
      _detailPending = null;
    });

    notifyListeners();
    return _detailPending!;
  }

  Future<List<FaultRequest>> _historyList(
    String technicianId,
    int isPlc,
    String? key,
  ) async {
    final response = await http
        .get(
          Uri.parse(
            '$_baseUrl/technician-history/$technicianId?is_plc=$isPlc',
          ),
          headers: _auth.authHeaders,
        )
        .timeout(const Duration(seconds: 30));

    if (key != _authKey) return [];

    if (response.statusCode == 401) {
      await _auth.clearSession();
      throw const _TeamApiError('Please sign in again.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (data['status'] == 401) {
      await _auth.clearSession();
      throw const _TeamApiError('Please sign in again.');
    }

    if (response.body.contains('No data available')) {
      return [];
    }

    if (response.statusCode != 200 || data['status'] != 200) {
      throw _TeamApiError(
        data['msg']?.toString() ?? 'Could not load history.',
      );
    }

    List<FaultRequest> read(
      String field,
      Map<String, Object> status,
    ) {
      final items = data[field] as List? ?? [];

      return items.map((item) {
        return FaultRequest.fromJson(
          {
            ...item as Map<String, dynamic>,
            ...status,
          },
          isPlc: isPlc == 1,
        );
      }).toList();
    }

    return [
      ...read('completed', {'progress_status': 3}),
      ...read(
        'rejected',
        {
          'progress_status': 0,
          'accepted_status': 2,
        },
      ),
    ];
  }

  Future<void> _fetchDetails(String technicianId) async {
    final key = _authKey;

    List<FaultRequest>? active;
    List<FaultRequest>? history;
    String? error;

    try {
      final responses = await Future.wait([
        http
            .get(
              Uri.parse('$_baseUrl/fault-list/$technicianId'),
              headers: _auth.authHeaders,
            )
            .timeout(const Duration(seconds: 30)),
        _historyList(technicianId, 1, key),
        _historyList(technicianId, 0, key),
      ]);

      if (key != _authKey || _selectedId != technicianId) {
        return;
      }

      final response = responses[0] as http.Response;

      if (response.statusCode == 401) {
        await _auth.clearSession();
        return;
      }

      final data =
          jsonDecode(response.body) as Map<String, dynamic>;

      if (data['status'] == 401) {
        await _auth.clearSession();
        return;
      }

      if (response.statusCode == 200 && data['status'] == 200) {
        final oldest = DateTime(1970);

        active = (data['results'] as List)
            .map((item) {
              final json = item as Map<String, dynamic>;

              return FaultRequest.fromJson(
                json,
                isPlc: '${json['is_plc']}' == '1',
              );
            })
            .where((job) {
              return {
                RequestStatus.assigned,
                RequestStatus.accepted,
                RequestStatus.inProgress,
                RequestStatus.onHold,
              }.contains(job.status);
            })
            .toList()
          ..sort(
            (a, b) => (b.createdAt ?? oldest).compareTo(
              a.createdAt ?? oldest,
            ),
          );
      } else if (response.body.contains('No data available')) {
        active = [];
      } else {
        throw _TeamApiError(
          data['msg']?.toString() ?? 'Could not load active jobs.',
        );
      }

      final oldest = DateTime(1970);

      history = [
        ...(responses[1] as List<FaultRequest>),
        ...(responses[2] as List<FaultRequest>),
      ]..sort(
          (a, b) => (b.createdAt ?? oldest).compareTo(
            a.createdAt ?? oldest,
          ),
        );
    } on _TeamApiError catch (e) {
      error = e.message;
    } on TimeoutException {
      error = 'The server took too long. Please try again.';
    } on http.ClientException {
      error = 'No internet connection. Please try again.';
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }

    if (key != _authKey || _selectedId != technicianId) {
      return;
    }

    if (active != null && history != null) {
      _activeJobs = active;
      _history = history;
    }

    _detailError = error;
    _detailLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}