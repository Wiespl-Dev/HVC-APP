import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/hospital_requests_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key});

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final systems = context.read<SystemsProvider>();
    final requests = context.read<HospitalRequestsProvider>();
    // SystemUser needs the systems list to filter the requests.
    if (context.read<AuthProvider>().user?['type'] == 'SystemUser') {
      await systems.loadSystems();
    }
    await requests.loadRequests();
  }

  bool _matches(FaultRequest r) => switch (_filter) {
        'Open' => r.status == RequestStatus.open,
        'Active' => r.status == RequestStatus.assigned ||
            r.status == RequestStatus.accepted ||
            r.status == RequestStatus.inProgress ||
            r.status == RequestStatus.onHold,
        'Solved' => r.status == RequestStatus.solved,
        _ => true,
      };

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<HospitalRequestsProvider>();
    final systems = context.watch<SystemsProvider>();
    final isSystemUser =
        context.watch<AuthProvider>().user?['type'] == 'SystemUser';
    final list = requests.visibleFor(systems).where(_matches).toList();
    final error = requests.error ?? (isSystemUser ? systems.error : null);

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Requests',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/hospital/report'),
        backgroundColor: AppColors.navy900,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Report a problem'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  for (final label in ['All', 'Open', 'Active', 'Solved']) ...[
                    _filterChip(label),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // Bottom space so the button does not hide the last card.
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: _content(requests, list, error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(HospitalRequestsProvider requests,
      List<FaultRequest> list, String? error) {
    if (requests.loading || (!requests.loaded && error == null)) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (error != null) {
      return [
        const SizedBox(height: 120),
        Text(error, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _load, child: const Text('Retry')),
      ];
    }
    if (list.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text(
          'No requests in this filter',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ];
    }
    return [
      for (final r in list) ...[
        _card(r),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _card(FaultRequest r) {
    return GestureDetector(
      onTap: () => context.push('/hospital/request/${r.key}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '#${r.id}  ${r.dateText}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusChip.fromStatus(r.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              r.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${r.systemName} · ${r.isPlc ? 'PLC' : 'Non-PLC'}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            if (r.comment.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                r.comment,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: AppColors.ink),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    final selected = _filter == label;
    return GestureDetector(
      onTap: () => setState(() => _filter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy900 : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.navy900 : AppColors.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}