import 'package:controller_android/models/fault_request_model.dart';
import 'package:flutter_test/flutter_test.dart';

String status(Object? assigned, Object? accepted, Object? progress) =>
    FaultRequest.fromJson({
      'id': 1,
      'fault_status': null,
      'assigned_status': assigned,
      'accepted_status': accepted,
      'progress_status': progress,
    }, isPlc: true)
        .status
        .name;

void main() {
  test('status comes from the number fields', () {
    expect(status(0, 0, 1), 'open');
    expect(status(null, null, null), 'open');
    expect(status(1, 0, 1), 'assigned');
    expect(status(1, 1, 1), 'accepted');
    expect(status(1, 2, 1), 'rejected');
    expect(status(1, 1, 2), 'inProgress');
    // Changed on the admin website, with no technician assigned.
    expect(status(0, 0, 2), 'inProgress');
    expect(status(0, 0, 3), 'solved');
    expect(status('0', '0', '4'), 'onHold');
  });
}
