import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../models/job_detail_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tech_history_provider.dart';
import '../../providers/tech_jobs_provider.dart';
import '../../services/job_detail_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/job_checklist.dart';
import '../../widgets/status_chip.dart';

/// Read only. Accept, start and solve come later with POST.
class JobScreen extends StatefulWidget {
  final String jobId;
  const JobScreen({super.key, required this.jobId});

  @override
  State<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<JobScreen> {
  FaultRequest? _job;
  JobDetail? _detail;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  /// Looks only in the technician's own Jobs and History lists.
  FaultRequest? _find(TechJobsProvider jobs, TechHistoryProvider history) {
    final active = jobs.byKey(widget.jobId);
    if (active != null) return active;
    for (final job in history.all) {
      if (job.key == widget.jobId) return job;
    }
    return null;
  }

  Future<void> _load({bool refresh = false}) async {
    final jobs = context.read<TechJobsProvider>();
    final history = context.read<TechHistoryProvider>();
    final auth = context.read<AuthProvider>();
    setState(() {
      _loading = true;
      _error = null;
    });

    if (refresh || _find(jobs, history) == null) await jobs.loadJobs();
    if (refresh || _find(jobs, history) == null) await history.loadHistory();
    if (!mounted) return;

    final job = _find(jobs, history);
    if (job == null) {
      setState(() {
        _job = null;
        _detail = null;
        _error = jobs.error ?? history.error;
        _loading = false;
      });
      return;
    }

    setState(() => _job = job);
    final result = await fetchJobDetail(auth, job);
    if (!mounted) return;
    setState(() {
      if (result.notFound) _job = null;
      _detail = result.detail;
      _error = result.error;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/tech/jobs'),
        ),
        title: Text(
          job == null ? 'Job' : '#${job.id}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: () => _load(refresh: true),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: job != null ? _details(job) : _missing(),
          ),
        ),
      ),
    );
  }

  List<Widget> _missing() {
    if (_loading) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    return [
      const SizedBox(height: 120),
      Text(_error ?? 'Job not found', textAlign: TextAlign.center),
      if (_error != null)
        TextButton(onPressed: _load, child: const Text('Retry')),
    ];
  }

  List<Widget> _details(FaultRequest job) {
    final detail = _detail;
    final system = [
      if (job.systemName.isNotEmpty) job.systemName,
      job.isPlc ? 'PLC' : 'Non-PLC',
    ].join(' · ');

    return [
      _box([
        Row(
          children: [
            const Text('Status',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
            const Spacer(),
            StatusChip.fromStatus(job.status),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          job.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        _row('Hospital', job.siteName),
        _row('System', system),
        _row('Reported', job.dateText),
        if (job.comment.isNotEmpty) ..._note('Comment', job.comment),
        if (detail != null && detail.technicianComment.isNotEmpty)
          ..._note('Technician comment', detail.technicianComment),
      ]),
      if (_loading) ...[
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
      ],
      if (_error != null) ...[
        const SizedBox(height: 16),
        Text(_error!, textAlign: TextAlign.center),
        TextButton(onPressed: _load, child: const Text('Retry')),
      ],
      if (detail != null && detail.photos.isNotEmpty) ...[
        const SizedBox(height: 16),
        _box([
          const Text(
            'Photos',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: detail.photos.map(_thumbnail).toList(),
          ),
        ]),
      ],
      if (detail != null)
        JobChecklist(
          key: ObjectKey(detail), // loads again after a refresh
          faultTypeId: detail.faultTypeId,
          doneIds: detail.doneIds,
        ),
    ];
  }

  Widget _photo(String url, BoxFit fit) => Image.network(
        Uri.parse('https://system.server.wiespl.com/')
            .resolve(url)
            .toString(),
        fit: fit,
        errorBuilder: (_, _, _) => const Center(
          child: Icon(Icons.broken_image_outlined, color: AppColors.muted),
        ),
      );

  Widget _thumbnail(String url) => GestureDetector(
        onTap: () => showDialog<void>(
          context: context,
          builder: (dialog) => Dialog.fullscreen(
            backgroundColor: Colors.black,
            child: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: InteractiveViewer(
                      child: _photo(url, BoxFit.contain),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(dialog),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 90,
            height: 90,
            color: AppColors.ground,
            child: _photo(url, BoxFit.cover),
          ),
        ),
      );

  List<Widget> _note(String label, String text) => [
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(text,
            style: const TextStyle(fontSize: 15, color: AppColors.ink)),
      ];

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

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value.isEmpty ? 'Not available' : value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      );
}