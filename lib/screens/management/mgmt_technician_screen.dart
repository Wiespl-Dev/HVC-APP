import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/mgmt_team_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class MgmtTechnicianScreen extends StatefulWidget {
  final String technicianId;
  final String name;
  const MgmtTechnicianScreen(
      {super.key, required this.technicianId, required this.name});

  @override
  State<MgmtTechnicianScreen> createState() => _MgmtTechnicianScreenState();
}

class _MgmtTechnicianScreenState extends State<MgmtTechnicianScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() =>
      context.read<MgmtTeamProvider>().loadJobs(widget.technicianId);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MgmtTeamProvider>();

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/mgmt/team'),
        ),
        title: Text(
          widget.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _load,
          child: _body(provider),
        ),
      ),
    );
  }

  Widget _body(MgmtTeamProvider provider) {
    // Show nothing until the data belongs to this technician.
    if (provider.techId != widget.technicianId || !provider.jobsLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.jobsError != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 120, 16, 16),
        children: [
          Text(provider.jobsError!, textAlign: TextAlign.center),
          TextButton(onPressed: _load, child: const Text('Retry')),
        ],
      );
    }

    // Each entry is a heading, an empty text or a job.
    final rows = <Object>[
      'Active jobs',
      if (provider.activeJobs.isEmpty)
        (empty: 'No active jobs')
      else
        ...provider.activeJobs,
      'History',
      if (provider.history.isEmpty)
        (empty: 'No finished jobs yet')
      else
        ...provider.history,
    ];

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: rows.length,
      itemBuilder: (_, i) {
        final row = rows[i];
        if (row is FaultRequest) return _card(row);
        if (row is String) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10, top: 6),
            child: Text(row,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700)),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text((row as ({String empty})).empty,
              style: const TextStyle(color: AppColors.muted)),
        );
      },
    );
  }

  Widget _card(FaultRequest job) {
    String text(String value) => value.isEmpty ? 'Not available' : value;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                  text(job.title),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              StatusChip.fromStatus(job.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('${text(job.siteName)} · ${text(job.systemName)}',
              style: const TextStyle(fontSize: 14, color: AppColors.ink)),
          const SizedBox(height: 4),
          Text('#${job.id}  ${job.dateText}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        ],
      ),
    );
  }
}