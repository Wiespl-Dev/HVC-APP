import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/hospital_requests_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class RequestDetailScreen extends StatefulWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final requests = context.read<HospitalRequestsProvider>();
      final systems = context.read<SystemsProvider>();
      if (!systems.loaded) await systems.loadSystems();
      if (!requests.loaded) await requests.loadRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<HospitalRequestsProvider>();
    final matches = requests
        .visibleFor(context.watch<SystemsProvider>())
        .where((r) => r.key == widget.requestId);
    final request = matches.isEmpty ? null : matches.first;

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          request == null ? 'Request' : 'Request #${request.id}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: request != null
            ? _details(request)
            : Center(
                child: requests.loading || !requests.loaded
                    ? const CircularProgressIndicator()
                    : const Text('Request not found'),
              ),
      ),
    );
  }

  Widget _details(FaultRequest r) {
    final solved = r.status == RequestStatus.solved;
    final onHold = r.status == RequestStatus.onHold;
    final working = r.status == RequestStatus.inProgress || onHold || solved;
    final assigned = working ||
        r.status == RequestStatus.assigned ||
        r.status == RequestStatus.accepted;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _box([
          Row(
            children: [
              const Text('Status',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const Spacer(),
              StatusChip.fromStatus(r.status),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            r.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${r.systemName} · ${r.isPlc ? 'PLC' : 'Non-PLC'}',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          Text(
            r.dateText,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          if (r.comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(r.comment,
                style: const TextStyle(fontSize: 15, color: AppColors.ink)),
          ],
        ]),
        const SizedBox(height: 16),
        _box([
          const Text(
            'Progress',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          _step('Reported', true, 'Problem reported'),
          _step(
            'Assigned',
            assigned,
            r.technicianName.isNotEmpty
                ? 'Technician: ${r.technicianName}'
                : 'No technician name yet',
          ),
          _step('In progress', working,
              onHold ? 'Work is on hold' : 'Technician is working'),
          _step('Solved', solved, 'Problem closed'),
        ]),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: () => context.push('/hospital/report/${r.systemId}'),
          child: const Text('Report another problem'),
        ),
      ],
    );
  }

  Widget _box(List<Widget> children) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      );

  Widget _step(String title, bool done, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: done ? AppColors.navy900 : AppColors.muted,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: done ? AppColors.ink : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}