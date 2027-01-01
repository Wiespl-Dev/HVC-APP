import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/fault_request_model.dart';
import '../../providers/mgmt_team_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class MgmtTechnicianDetailScreen extends StatefulWidget {
  final String technicianId;

  const MgmtTechnicianDetailScreen({
    super.key,
    required this.technicianId,
  });

  @override
  State<MgmtTechnicianDetailScreen> createState() =>
      _MgmtTechnicianDetailScreenState();
}

class _MgmtTechnicianDetailScreenState
    extends State<MgmtTechnicianDetailScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<MgmtTeamProvider>()
            .loadTechnicianDetails(widget.technicianId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MgmtTeamProvider>();

    final isCurrent =
        provider.selectedId == widget.technicianId;

    final loading = !isCurrent || provider.detailLoading;

    final error = isCurrent ? provider.detailError : null;

    final active = isCurrent
        ? provider.activeJobs
        : const <FaultRequest>[];

    final history = isCurrent
        ? provider.history
        : const <FaultRequest>[];

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          'Technician',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadTechnicianDetails(
          widget.technicianId,
          refresh: true,
        ),
        child: loading
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 240),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : error != null
                ? _message([
                    Text(
                      error,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () {
                        provider.loadTechnicianDetails(
                          widget.technicianId,
                          refresh: true,
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ])
                : ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      _sectionTitle('Active jobs', active.length),
                      if (active.isEmpty)
                        _empty('No active jobs')
                      else
                        for (final job in active) _jobCard(job),
                      const SizedBox(height: 18),
                      _sectionTitle('History', history.length),
                      if (history.isEmpty)
                        _empty('No job history')
                      else
                        for (final job in history) _jobCard(job),
                    ],
                  ),
      ),
    );
  }

  Widget _sectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _empty(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.muted,
        ),
      ),
    );
  }

  Widget _jobCard(FaultRequest job) {
    String value(String text) {
      return text.trim().isEmpty ? 'Not available' : text;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  value(job.title),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              StatusChip.fromStatus(job.status),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            '${value(job.siteName)} · ${value(job.systemName)}',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            job.isPlc ? 'PLC' : 'Non-PLC',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
          if (job.dateText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              job.dateText,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _message(List<Widget> children) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
      children: children,
    );
  }
}