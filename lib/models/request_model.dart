import '../widgets/status_chip.dart';

class ServiceRequest {
  final String id;
  final String systemId;
  final String systemName;
  final String title;
  final String description;
  final RequestStatus status;
  final bool isPlc;
  final DateTime createdAt;
  final DateTime? solvedAt;
  final String? technicianName;
  final List<String> photoPaths;

  const ServiceRequest({
    required this.id,
    required this.systemId,
    required this.systemName,
    required this.title,
    required this.description,
    required this.status,
    required this.isPlc,
    required this.createdAt,
    this.solvedAt,
    this.technicianName,
    this.photoPaths = const [],
  });

  ServiceRequest copyWith({
    RequestStatus? status,
    DateTime? solvedAt,
    String? technicianName,
  }) {
    return ServiceRequest(
      id: id,
      systemId: systemId,
      systemName: systemName,
      title: title,
      description: description,
      status: status ?? this.status,
      isPlc: isPlc,
      createdAt: createdAt,
      solvedAt: solvedAt ?? this.solvedAt,
      technicianName: technicianName ?? this.technicianName,
      photoPaths: photoPaths,
    );
  }
}

// Shared demo list — replace with API later
final List<ServiceRequest> demoRequests = [
  ServiceRequest(
    id: 'REQ-1001',
    systemId: '1',
    systemName: 'OT-1',
    title: 'Temperature out of range',
    description: 'Temp reads 24.5 °C, set-point is 21.0 °C.',
    status: RequestStatus.open,
    isPlc: true,
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  ServiceRequest(
    id: 'REQ-1002',
    systemId: '2',
    systemName: 'OT-2',
    title: 'Humidity sensor fault',
    description: 'RH stuck at 48 %.',
    status: RequestStatus.assigned,
    isPlc: true,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    technicianName: 'Ravi Kumar',
  ),
  ServiceRequest(
    id: 'REQ-1003',
    systemId: '4',
    systemName: 'ICU-1',
    title: 'System fault alarm',
    description: 'Fault light blinking continuously.',
    status: RequestStatus.inProgress,
    isPlc: true,
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    technicianName: 'Suresh',
  ),
  ServiceRequest(
    id: 'REQ-1004',
    systemId: '3',
    systemName: 'OT-3',
    title: 'Set-point change request',
    description: 'Need RH set to 60 %.',
    status: RequestStatus.pending,
    isPlc: false,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
];