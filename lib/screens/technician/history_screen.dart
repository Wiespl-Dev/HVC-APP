import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/tech_history_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'All'; // All | PLC | Non-PLC

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TechHistoryProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<TechHistoryProvider>();
    final list = history.all.where((j) {
      if (_filter == 'PLC') return j.isPlc;
      if (_filter == 'Non-PLC') return !j.isPlc;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'History',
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
                  for (final label in ['All', 'PLC', 'Non-PLC']) ...[
                    _filterChip(label),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: history.loadHistory,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: _content(history, list),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
      TechHistoryProvider history, List<FaultRequest> list) {
    if (history.all.isEmpty && (history.loading || !history.loaded)) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (history.error != null) {
      return [
        const SizedBox(height: 120),
        Text(history.error!, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: history.loadHistory,
          child: const Text('Retry'),
        ),
      ];
    }
    if (list.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text(
          'No finished jobs yet',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ];
    }
    return [
      for (final job in list) ...[
        _card(job),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _card(FaultRequest job) {
    final system = [
      if (job.systemName.isNotEmpty) job.systemName,
      job.isPlc ? 'PLC' : 'Non-PLC',
    ].join(' · ');

    return GestureDetector(
      onTap: () => context.push('/tech/job/${job.key}'),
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
                    '#${job.id}  ${job.dateText}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusChip.fromStatus(job.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              job.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            if (job.siteName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(job.siteName,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink)),
            ],
            const SizedBox(height: 4),
            Text(system,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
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