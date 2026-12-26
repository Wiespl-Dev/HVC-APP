import 'package:flutter/foundation.dart';

import '../widgets/status_chip.dart';

class ProblemOption {
  final int id;
  final String name;
  const ProblemOption({required this.id, required this.name});
}

class FaultRequest {
  final String id;
  final String systemId;
  final String systemName;
  final String title;
  final String comment;
  final String technicianName;
  final RequestStatus status;
  final bool isPlc;
  final DateTime? createdAt;

  const FaultRequest({
    required this.id,
    required this.systemId,
    required this.systemName,
    required this.title,
    required this.comment,
    required this.technicianName,
    required this.status,
    required this.isPlc,
    required this.createdAt,
  });

  /// PLC and non-PLC lists can use the same numbers, so keep them apart.
  String get key => '${isPlc ? 'plc' : 'non'}-$id';

  factory FaultRequest.fromJson(Map<String, dynamic> json,
      {required bool isPlc}) {
    // Temporary check: remove before commit.
    final statusFields = json.entries
        .where((e) => e.key.toLowerCase().contains('status'))
        .map((e) => '${e.key}=${e.value}')
        .join(', ');
    debugPrint('Request ${json['id']}: $statusFields');
    debugPrint('Fields: ${json.keys.join(', ')}');

    return FaultRequest(
      id: _text(json['id']),
      systemId: _text(json['system_id']),
      systemName: _text(json['system_name']),
      title: _text(json['error']),
      comment: _text(json['comment']),
      technicianName: _text(json['technician_name']),
      status: _status(json['fault_status']),
      isPlc: isPlc,
      createdAt: _date(_text(json['created_date'])),
    );
  }

  static String _text(Object? value) => value == null ? '' : '$value'.trim();

  static RequestStatus _status(Object? value) => switch (value) {
        'assigned' => RequestStatus.assigned,
        'accepted' => RequestStatus.accepted,
        'in_progress' => RequestStatus.inProgress,
        'solved' => RequestStatus.solved,
        'rejected' => RequestStatus.rejected,
        _ => RequestStatus.open,
      };

  // The server sends day-month-year: 26-12-2026 10:30:00
  static DateTime? _date(String value) {
    final m = RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4}) (\d{1,2}):(\d{2})')
        .firstMatch(value);
    if (m == null) return null;
    int part(int i) => int.parse(m.group(i)!);
    return DateTime(part(3), part(2), part(1), part(4), part(5));
  }

  String get dateText {
    final d = createdAt;
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final half = d.hour < 12 ? 'AM' : 'PM';
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute $half';
  }
}