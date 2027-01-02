import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../models/job_detail_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/mgmt_service_requests_provider.dart';
import '../../services/job_detail_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/job_checklist.dart';
import '../../widgets/status_chip.dart';

class MgmtRequestDetailScreen extends StatefulWidget {
  final String requestId; // the job key, for example plc-5702
  const MgmtRequestDetailScreen({super.key, required this.requestId});

  @override
  State<MgmtRequestDetailScreen> createState() =>
      _MgmtRequestDetailScreenState();
}

class _MgmtRequestDetailScreenState extends State<MgmtRequestDetailScreen> {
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

  (FaultRequest, FaultSource)? _find(MgmtServiceRequestsProvider provider) {
    for (final source in FaultSource.values) {
      for (final job in provider.list(source) ?? <FaultRequest>[]) {
        if (job.key == widget.requestId) return (job, source);
      }
    }
    return null;
  }

  Future<void> _load({bool refresh = false}) async {
    final provider = context.read<MgmtServiceRequestsProvider>();
    final auth = context.read<AuthProvider>();
    setState(() {
      _loading = true;
      _error = null;
    });

    var found = _find(provider);
    if (found != null && refresh) {
      await provider.load(found.$2);
      found = _find(provider);
    }
    // Opened directly: load lists until the request is found.
    for (final source in FaultSource.values) {
      if (found != null) break;
      if (provider.list(source) == null || refresh) {
        await provider.load(source);
        found = _find(provider);
      }
    }
    if (!mounted) return;

    if (found == null) {
      String? listError;
      for (final source in FaultSource.values) {
        listError ??= provider.error(source);
      }
      setState(() {
        _job = null;
        _detail = null;
        _error = listError;
        _loading = false;
      });
      return;
    }

    final job = found.$1;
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
              context.canPop() ? context.pop() : context.go('/mgmt/requests'),
        ),
        title: Text(
          job == null ? 'Request' : 'Request #${job.id}',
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
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: job == null ? _missing() : _details(job),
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
      Text(_error ?? 'Request not found', textAlign: TextAlign.center),
      if (_error != null)
        TextButton(onPressed: _reload, child: const Text('Retry')),
    ];
  }

  List<Widget> _details(FaultRequest job) {
    final detail = _detail;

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
          job.title.isEmpty ? 'Not available' : job.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        _row('Hospital', job.siteName),
        _row('System', job.systemName),
        _row('Type', job.isPlc ? 'PLC' : 'Non-PLC'),
        _row('Reported', job.dateText),
        _row(
          'Technician',
          job.technicianName.isEmpty ? 'Not assigned' : job.technicianName,
        ),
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
        TextButton(onPressed: _reload, child: const Text('Retry')),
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