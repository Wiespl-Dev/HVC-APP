import 'package:material_ui/material_ui.dart';

enum RequestStatus {
  open,
  assigned,
  accepted,
  inProgress,
  onHold,
  solved,
  rejected,
  pending,
  applied,
}

class StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    required this.bg,
  });

  factory StatusChip.fromStatus(RequestStatus s) {
    switch (s) {
      case RequestStatus.open:
        return const StatusChip(
          label: 'Open',
          color: Color(0xFFB45309),
          bg: Color(0xFFFEF3C7),
        );
      case RequestStatus.assigned:
        return const StatusChip(
          label: 'Assigned',
          color: Color(0xFF1E40AF),
          bg: Color(0xFFDBEAFE),
        );
      case RequestStatus.accepted:
        return const StatusChip(
          label: 'Accepted',
          color: Color(0xFF0F766E),
          bg: Color(0xFFCCFBF1),
        );
      case RequestStatus.inProgress:
        return const StatusChip(
          label: 'In progress',
          color: Color(0xFF6B21A8),
          bg: Color(0xFFF3E8FF),
        );
      case RequestStatus.onHold:
        return const StatusChip(
          label: 'On hold',
          color: Color(0xFF475569),
          bg: Color(0xFFE2E8F0),
        );
      case RequestStatus.solved:
        return const StatusChip(
          label: 'Solved',
          color: Color(0xFF166534),
          bg: Color(0xFFDCFCE7),
        );
      case RequestStatus.rejected:
        return const StatusChip(
          label: 'Rejected',
          color: Color(0xFF991B1B),
          bg: Color(0xFFFEE2E2),
        );
      case RequestStatus.pending:
        return const StatusChip(
          label: 'Pending',
          color: Color(0xFFB45309),
          bg: Color(0xFFFEF3C7),
        );
      case RequestStatus.applied:
        return const StatusChip(
          label: 'Applied',
          color: Color(0xFF166534),
          bg: Color(0xFFDCFCE7),
        );
    }
  }

  factory StatusChip.systemRunning() => const StatusChip(
        label: 'Running',
        color: Color(0xFF166534),
        bg: Color(0xFFDCFCE7),
      );

  factory StatusChip.systemFault() => const StatusChip(
        label: 'Fault',
        color: Color(0xFF991B1B),
        bg: Color(0xFFFEE2E2),
      );

  factory StatusChip.systemStopped() => const StatusChip(
        label: 'Stopped',
        color: Color(0xFF475569),
        bg: Color(0xFFE2E8F0),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}