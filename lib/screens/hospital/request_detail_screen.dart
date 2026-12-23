import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../models/request_model.dart';
import '../../widgets/status_chip.dart';

class RequestDetailScreen extends StatefulWidget {
  final String requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  late ServiceRequest _request;

  @override
  void initState() {
    super.initState();
    _request = demoRequests.firstWhere(
      (r) => r.id == widget.requestId,
      orElse: () => demoRequests.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chip = StatusChip.fromStatus(_request.status);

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
          _request.id,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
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
                      const Text('Status',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.muted)),
                      const Spacer(),
                      chip,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _request.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_request.systemName} · ${_request.isPlc ? 'PLC' : 'Non-PLC'}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.muted),
                  ),
                  if (_request.description.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      _request.description,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.ink),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Timeline
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Progress',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _timelineStep('Reported', true, 'Client reported the problem'),
                  _timelineStep(
                    'Assigned',
                    _request.technicianName != null,
                    _request.technicianName != null
                        ? 'Assigned to ${_request.technicianName}'
                        : 'Waiting for a technician',
                  ),
                  _timelineStep(
                    'In progress',
                    _request.status == RequestStatus.inProgress ||
                        _request.status == RequestStatus.solved,
                    'Technician is working',
                  ),
                  _timelineStep(
                    'Solved',
                    _request.status == RequestStatus.solved,
                    'Closed with a report',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Send another request button
            ElevatedButton(
              onPressed: () => context.push('/hospital/report/${_request.systemId}'),
              child: const Text('Report another problem'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineStep(String title, bool done, String subtitle) {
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
                Text(
                  subtitle,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}