import 'package:material_ui/material_ui.dart';
import '../models/request_model.dart';
import '../models/general_request_model.dart';
import '../widgets/status_chip.dart';

class RequestsProvider extends ChangeNotifier {
  List<ServiceRequest> get services => demoRequests;
  List<GeneralRequest> get generals => demoGeneralRequests;

  // ---- SERVICE REQUESTS ----

  void addServiceRequest({
    required String systemId,
    required String systemName,
    required String title,
    required String description,
    required bool isPlc,
  }) {
    demoRequests.insert(
      0,
      ServiceRequest(
        id: 'REQ-${1000 + demoRequests.length + 1}',
        systemId: systemId,
        systemName: systemName,
        title: title,
        description: description,
        status: RequestStatus.open,
        isPlc: isPlc,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateServiceStatus(String id, RequestStatus status, {String? tech}) {
    final idx = demoRequests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    demoRequests[idx] = demoRequests[idx].copyWith(
      status: status,
      technicianName: tech ?? demoRequests[idx].technicianName,
    );
    notifyListeners();
  }

  void assignTechnician(String id, String technician) {
    final idx = demoRequests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    demoRequests[idx] = demoRequests[idx].copyWith(
      status: RequestStatus.assigned,
      technicianName: technician,
    );
    notifyListeners();
  }

  List<ServiceRequest> byStatus(Set<RequestStatus> statuses) =>
      demoRequests.where((r) => statuses.contains(r.status)).toList();

  // ---- GENERAL REQUESTS ----

  void addGeneralRequest({
    required String systemId,
    required String systemName,
    required String type,
    required String description,
  }) {
    demoGeneralRequests.insert(
      0,
      GeneralRequest(
        id: 'GEN-${2000 + demoGeneralRequests.length + 1}',
        systemId: systemId,
        systemName: systemName,
        type: type,
        description: description,
        status: RequestStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void decideGeneralRequest(String id, RequestStatus status) {
    final idx = demoGeneralRequests.indexWhere((g) => g.id == id);
    if (idx == -1) return;
    demoGeneralRequests[idx] = demoGeneralRequests[idx].copyWith(
      status: status,
      decidedBy: 'Service desk',
    );
    notifyListeners();
  }

  // Counts for Management Dashboard
  int countPlc() => demoRequests.where((r) => r.isPlc).length;
  int countNonPlc() => demoRequests.where((r) => !r.isPlc).length;
  int countOpen() =>
      demoRequests.where((r) => r.status == RequestStatus.open).length;
  int countActive() => demoRequests
      .where((r) =>
          r.status == RequestStatus.assigned ||
          r.status == RequestStatus.accepted ||
          r.status == RequestStatus.inProgress)
      .length;
  int countSolved() =>
      demoRequests.where((r) => r.status == RequestStatus.solved).length;
  int countPending() =>
      demoRequests.where((r) => r.status == RequestStatus.pending).length +
      demoGeneralRequests.where((g) => g.status == RequestStatus.pending).length;
}