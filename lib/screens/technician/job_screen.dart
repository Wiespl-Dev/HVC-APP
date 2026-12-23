import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/request_model.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/status_chip.dart';

class JobScreen extends StatefulWidget {
  final String jobId;
  const JobScreen({super.key, required this.jobId});

  @override
  State<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<JobScreen> {
  late ServiceRequest _job;
  bool _helperAssigned = false;
  final Set<String> _checked = {};
  final _commentCtrl = TextEditingController();

  static const _checklist = [
    'Check power supply',
    'Inspect sensor wiring',
    'Clean filters',
    'Verify temp/RH readings',
    'Test alarm',
  ];

  @override
  void initState() {
    super.initState();
    _job = demoRequests.firstWhere(
      (r) => r.id == widget.jobId,
      orElse: () => demoRequests.first,
    );
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _updateStatus(RequestStatus newStatus) {
    context.read<RequestsProvider>().updateServiceStatus(_job.id, newStatus);
    setState(() {
      _job = _job.copyWith(status: newStatus);
    });
  }

  @override
  Widget build(BuildContext context) {
    final chip = StatusChip.fromStatus(_job.status);
    final canAccept = _job.status == RequestStatus.assigned;
    final canReject = _job.status == RequestStatus.assigned;
    final canStart = _job.status == RequestStatus.accepted;
    final canSolve = _job.status == RequestStatus.inProgress;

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
          _job.id,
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
                    _job.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_job.systemName} · ${_job.isPlc ? 'PLC' : 'Non-PLC'}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.muted),
                  ),
                  if (_job.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _job.description,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.ink),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (canAccept || canReject)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        _updateStatus(RequestStatus.rejected);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Job rejected — back to management.')),
                        );
                        context.pop();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: const Color(0xFF991B1B),
                        side: const BorderSide(color: Color(0xFF991B1B)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _updateStatus(RequestStatus.accepted),
                      child: const Text('Accept'),
                    ),
                  ),
                ],
              ),
            if (canStart)
              ElevatedButton(
                onPressed: () => _updateStatus(RequestStatus.inProgress),
                child: const Text('Start job'),
              ),
            if (_job.status == RequestStatus.accepted ||
                _job.status == RequestStatus.inProgress) ...[
              const SizedBox(height: 16),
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
                      'Checklist',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._checklist.map((item) {
                      final checked = _checked.contains(item);
                      return CheckboxListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        value: checked,
                        onChanged: (v) {
                          setState(() {
                            if (v == true) {
                              _checked.add(item);
                            } else {
                              _checked.remove(item);
                            }
                          });
                        },
                        title: Text(
                          item,
                          style: const TextStyle(
                              fontSize: 14, color: AppColors.ink),
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Helper assigned',
                        style: TextStyle(fontSize: 15, color: AppColors.ink),
                      ),
                    ),
                    Switch(
                      value: _helperAssigned,
                      onChanged: (v) => setState(() => _helperAssigned = v),
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.navy900,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text('Photos',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _photoSlot()),
                  const SizedBox(width: 8),
                  Expanded(child: _photoSlot()),
                  const SizedBox(width: 8),
                  Expanded(child: _addPhotoSlot()),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Comment',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 8),
              TextField(
                controller: _commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add a note about the work done',
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (canSolve)
              ElevatedButton(
                onPressed: () {
                  _updateStatus(RequestStatus.solved);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Job marked as solved.')),
                  );
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF166534),
                ),
                child: const Text('Mark solved'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoSlot() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.ground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line),
        ),
      ),
    );
  }

  Widget _addPhotoSlot() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line, width: 1.5),
        ),
        child: const Icon(Icons.add, color: AppColors.ink),
      ),
    );
  }
}