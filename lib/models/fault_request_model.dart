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
  final String siteName;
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
    this.siteName = '',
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
    return FaultRequest(
      id: _text(json['id']),
      systemId: _text(json['system_id']),
      systemName: _text(json['system_name']),
      siteName: _text(json['site_name']),
      title: _text(json['error']),
      comment: _text(json['comment']),
      technicianName: _text(json['technician_name']),
      status: _status(json),
      isPlc: isPlc,
      // The technician API sends created_at instead of created_date.
      createdAt: _date(_text(json['created_date'])) ??
          DateTime.tryParse(_text(json['created_at']))?.toLocal(),
    );
  }

  static String _text(Object? value) => value == null ? '' : '$value'.trim();

  // The server's own fault_status is often missing, so use the numbers.
  // progress: 1 open, 2 in progress, 3 completed, 4 halt
  // accepted: 1 accepted, 2 rejected
  static RequestStatus _status(Map<String, dynamic> json) {
    int n(String key) => int.tryParse('${json[key]}') ?? 0;
    final progress = n('progress_status');
    final accepted = n('accepted_status');

    if (progress == 3) return RequestStatus.solved;
    if (progress == 4) return RequestStatus.onHold;
    if (accepted == 2) return RequestStatus.rejected;
    if (progress == 2) return RequestStatus.inProgress;
    if (accepted == 1) return RequestStatus.accepted;
    if (n('assigned_status') == 1) return RequestStatus.assigned;
    return RequestStatus.open;
  }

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