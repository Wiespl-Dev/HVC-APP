import '../widgets/status_chip.dart';

class GeneralRequest {
  final String id;
  final String systemId;
  final String systemName;
  final String type; // MPIN | Set-point | User | Rename
  final String description;
  final RequestStatus status; // pending | applied | rejected
  final DateTime createdAt;
  final String? decidedBy;

  const GeneralRequest({
    required this.id,
    required this.systemId,
    required this.systemName,
    required this.type,
    required this.description,
    required this.status,
    required this.createdAt,
    this.decidedBy,
  });

  GeneralRequest copyWith({
    RequestStatus? status,
    String? decidedBy,
  }) {
    return GeneralRequest(
      id: id,
      systemId: systemId,
      systemName: systemName,
      type: type,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
      decidedBy: decidedBy ?? this.decidedBy,
    );
  }
}

// Shared demo list — replace with API later
final List<GeneralRequest> demoGeneralRequests = [
  GeneralRequest(
    id: 'GEN-2001',
    systemId: '1',
    systemName: 'OT-1',
    type: 'Set-point',
    description: 'Change temperature set-point to 22.0 °C',
    status: RequestStatus.pending,
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
  ),
  GeneralRequest(
    id: 'GEN-2002',
    systemId: '3',
    systemName: 'OT-3',
    type: 'MPIN',
    description: 'Reset control panel MPIN',
    status: RequestStatus.applied,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    decidedBy: 'Service desk',
  ),
];