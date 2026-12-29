import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../models/job_detail_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tech_history_provider.dart';
import '../../providers/tech_jobs_provider.dart';
import '../../services/job_action_service.dart';
import '../../services/job_detail_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/job_checklist.dart';
import '../../widgets/status_chip.dart';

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
  bool _sending = false;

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

  Future<void> _reload() => _load(refresh: true);

  /// 1 = accept, 2 = reject.
  Future<void> _answer(FaultRequest job, int acceptedStatus) async {
    if (_sending) return;
    setState(() => _sending = true); // blocks a second tap at once
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (acceptedStatus == 2) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Reject this job?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Reject'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (yes != true) {
        setState(() => _sending = false);
        return;
      }
    }

    final error = await postJobAction(
      auth,
      'service/accepted-status/${job.id}/update',
      {'accepted_status': acceptedStatus},
    );
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(
      content: Text(error ??
          (acceptedStatus == 1 ? 'Job accepted.' : 'Job rejected.')),
    ));

    // Always show what the server has now.
    await _reload();
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: AppColors.ground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.ink),
            onPressed: _sending
                ? null
                : () => context.canPop()
                    ? context.pop()
                    : context.go('/tech/jobs'),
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
            onRefresh: () async {
              if (!_sending) await _reload();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: job != null ? _details(job) : _missing(),
            ),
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
        TextButton(onPressed: _reload, child: const Text('Retry')),
    ];
  }

  List<Widget> _buttons(FaultRequest job) {
    if (job.status != RequestStatus.assigned) return const [];
    final busy = _sending || _loading;

    return [
      const SizedBox(height: 16),
      ElevatedButton(
        onPressed: busy ? null : () => _answer(job, 1),
        child: _sending
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Accept job'),
      ),
      const SizedBox(height: 10),
      OutlinedButton(
        onPressed: busy ? null : () => _answer(job, 2),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: const Color(0xFF991B1B),
          side: const BorderSide(color: Color(0xFF991B1B)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text('Reject'),
      ),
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
      ..._buttons(job),
      if (_loading) ...[
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
      ],
      if (_error != null) ...[
        const SizedBox(height: 16),
        Text(_error!, textAlign: TextAlign.center),
        TextButton(
          onPressed: _sending ? null : _reload,
          child: const Text('Retry'),
        ),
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