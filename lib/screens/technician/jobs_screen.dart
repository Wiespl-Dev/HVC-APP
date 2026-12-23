import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../models/request_model.dart';
import '../../widgets/status_chip.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  String _filter = 'All'; // All | PLC | Non-PLC

  List<ServiceRequest> get _activeJobs => demoRequests
      .where((r) =>
          r.status == RequestStatus.assigned ||
          r.status == RequestStatus.accepted ||
          r.status == RequestStatus.inProgress)
      .where((r) {
        if (_filter == 'PLC') return r.isPlc;
        if (_filter == 'Non-PLC') return !r.isPlc;
        return true;
      })
      .toList();

  @override
  Widget build(BuildContext context) {
    final jobs = _activeJobs;

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Jobs',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  _filterChip('All'),
                  const SizedBox(width: 8),
                  _filterChip('PLC'),
                  const SizedBox(width: 8),
                  _filterChip('Non-PLC'),
                ],
              ),
            ),
            Expanded(
              child: jobs.isEmpty
                  ? const Center(
                      child: Text(
                        'No active jobs',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: jobs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final r = jobs[i];
                        return _JobCard(
                          request: r,
                          onTap: () =>
                              context.push('/tech/job/${r.id}'),
                        );
                      },
                    ),
            ),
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

class _JobCard extends StatelessWidget {
  final ServiceRequest request;
  final VoidCallback onTap;

  const _JobCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final chip = StatusChip.fromStatus(request.status);

    return GestureDetector(
      onTap: onTap,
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
                    request.id,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                chip,
              ],
            ),
            const SizedBox(height: 6),
            Text(
              request.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${request.systemName} · ${request.isPlc ? 'PLC' : 'Non-PLC'}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}