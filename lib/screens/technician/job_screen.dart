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

  Future<bool> _confirm(String question, String yesLabel) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(yesLabel),
          ),
        ],
      ),
    );
    return yes == true;
  }

  /// Sends one action, then loads the job again from the server.
  Future<void> _send({
    required String path,
    required Map<String, Object> body,
    required String success,
    String? question,
    String yesLabel = 'Yes',
  }) async {
    if (_sending) return;
    setState(() => _sending = true); // blocks a second tap at once
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.of(context);

    if (question != null) {
      final yes = await _confirm(question, yesLabel);
      if (!mounted) return;
      if (!yes) {
        setState(() => _sending = false);
        return;
      }
    }

    final error = await postJobAction(auth, path, body);
    if (!mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(error ?? success)));

    // Always show what the server has now.
    await _reload();
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _openFinish(FaultRequest job) async {
    if (_sending) return;
    setState(() => _sending = true);
    await context.push('/tech/job/${job.key}/finish');
    if (!mounted) return;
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

  Widget _mainButton(String label, VoidCallback onPressed) => ElevatedButton(
        onPressed: _sending || _loading ? null : onPressed,
        child: _sending
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      );

  Widget _outlineButton(String label, Color color, VoidCallback onPressed) =>
      OutlinedButton(
        onPressed: _sending || _loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: color,
          side: BorderSide(color: color),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label),
      );

  List<Widget> _buttons(FaultRequest job) {
    final accept = 'service/accepted-status/${job.id}/update';
    final progress = 'service/progress-status/${job.id}/update';

    final buttons = switch (job.status) {
      RequestStatus.assigned => [
          _mainButton(
            'Accept job',
            () => _send(
              path: accept,
              body: {'accepted_status': 1},
              success: 'Job accepted.',
            ),
          ),
          const SizedBox(height: 10),
          _outlineButton(
            'Reject',
            const Color(0xFF991B1B),
            () => _send(
              path: accept,
              body: {'accepted_status': 2},
              success: 'Job rejected.',
              question: 'Reject this job?',
              yesLabel: 'Reject',
            ),
          ),
        ],
      RequestStatus.accepted => [
          _mainButton(
            'Start job',
            () => _send(
              path: progress,
              body: {'progress_status': 2},
              success: 'Job started.',
            ),
          ),
        ],
      RequestStatus.inProgress => [
          _mainButton('Finish job', () => _openFinish(job)),
          const SizedBox(height: 10),
          _outlineButton(
            'Put on hold',
            AppColors.navy900,
            () => _send(
              path: progress,
              body: {'progress_status': 4},
              success: 'Job put on hold.',
              question: 'Put this job on hold?',
              yesLabel: 'Put on hold',
            ),
          ),
        ],
      RequestStatus.onHold => [
          _mainButton(
            'Resume job',
            () => _send(
              path: progress,
              body: {'progress_status': 2},
              success: 'Job resumed.',
            ),
          ),
        ],
      _ => <Widget>[], // Solved and Rejected: no buttons
    };

    if (buttons.isEmpty) return const [];
    return [const SizedBox(height: 16), ...buttons];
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