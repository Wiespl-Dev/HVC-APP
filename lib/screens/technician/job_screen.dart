import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/tech_jobs_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

/// Read only. Accept, start and solve come later with POST.
class JobScreen extends StatefulWidget {
  final String jobId;
  const JobScreen({super.key, required this.jobId});

  @override
  State<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<JobScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final jobs = context.read<TechJobsProvider>();
      if (!jobs.loaded) jobs.loadJobs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final jobs = context.watch<TechJobsProvider>();
    final job = jobs.byKey(widget.jobId);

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
        child: job != null ? _details(job) : _missing(jobs),
      ),
    );
  }

  Widget _missing(TechJobsProvider jobs) {
    if (jobs.loading || !jobs.loaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (jobs.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(jobs.error!, textAlign: TextAlign.center),
            TextButton(onPressed: jobs.loadJobs, child: const Text('Retry')),
          ],
        ),
      );
    }
    return const Center(child: Text('Job not found'));
  }

  Widget _details(FaultRequest job) {
    final system = [
      if (job.systemName.isNotEmpty) job.systemName,
      job.isPlc ? 'PLC' : 'Non-PLC',
    ].join(' · ');

    return ListView(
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
                      style:
                          TextStyle(fontSize: 13, color: AppColors.muted)),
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
              if (job.comment.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('Comment',
                    style: TextStyle(fontSize: 13, color: AppColors.muted)),
                const SizedBox(height: 4),
                Text(job.comment,
                    style:
                        const TextStyle(fontSize: 15, color: AppColors.ink)),
              ],
            ],
          ),
        ),
      ],
    );
  }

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