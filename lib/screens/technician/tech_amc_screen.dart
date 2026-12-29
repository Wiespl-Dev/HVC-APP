import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/amc_service_model.dart';
import '../../providers/tech_amc_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

/// Status chip for an AMC service. Also used by the detail page.
Widget? amcStatusChip(int? status) => switch (status) {
      0 => const StatusChip(
          label: 'Pending',
          color: Color(0xFFB45309),
          bg: Color(0xFFFEF3C7)),
      1 => const StatusChip(
          label: 'Accepted',
          color: Color(0xFF0F766E),
          bg: Color(0xFFCCFBF1)),
      2 => const StatusChip(
          label: 'Completed',
          color: Color(0xFF166534),
          bg: Color(0xFFDCFCE7)),
      3 => const StatusChip(
          label: 'Rejected',
          color: Color(0xFF991B1B),
          bg: Color(0xFFFEE2E2)),
      4 => const StatusChip(
          label: 'On hold',
          color: Color(0xFF475569),
          bg: Color(0xFFE2E8F0)),
      5 => const StatusChip(
          label: 'In progress',
          color: Color(0xFF6B21A8),
          bg: Color(0xFFF3E8FF)),
      _ => null,
    };

class TechAmcScreen extends StatefulWidget {
  const TechAmcScreen({super.key});

  @override
  State<TechAmcScreen> createState() => _TechAmcScreenState();
}

class _TechAmcScreenState extends State<TechAmcScreen> {
  String _filter = 'All'; // All | Open | Completed

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TechAmcProvider>().loadServices();
    });
  }

  List<AmcServiceModel> _filtered(List<AmcServiceModel> all) {
    final list = all.where((s) {
      if (_filter == 'Open') return s.isOpen;
      if (_filter == 'Completed') return s.isCompleted;
      return true;
    }).toList();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    list.sort((a, b) {
      final x = a.date;
      final y = b.date;
      // Services without a date go last.
      if (x == null || y == null) {
        return x == y ? 0 : (x == null ? 1 : -1);
      }
      // Open: closest to today first. Others: newest first.
      return _filter == 'Open'
          ? x.difference(today).abs().compareTo(y.difference(today).abs())
          : y.compareTo(x);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final amc = context.watch<TechAmcProvider>();

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/tech/account'),
        ),
        title: const Text(
          'AMC services',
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
                  for (final label in ['All', 'Open', 'Completed']) ...[
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == label,
                      onSelected: (_) => setState(() => _filter = label),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: amc.loadServices,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: _content(amc, _filtered(amc.all)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(TechAmcProvider amc, List<AmcServiceModel> list) {
    if (amc.all.isEmpty && (amc.loading || !amc.loaded)) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (amc.error != null) {
      return [
        const SizedBox(height: 120),
        Text(amc.error!, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: amc.loadServices,
          child: const Text('Retry'),
        ),
      ];
    }
    if (list.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text(
          'No AMC services',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ];
    }
    return [
      for (final service in list) ...[
        _card(service),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _card(AmcServiceModel s) {
    return GestureDetector(
      onTap: () => context.push('/tech/amc/${s.id}'),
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
                    s.systemName.isEmpty
                        ? 'System not available'
                        : s.systemName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                ?amcStatusChip(s.status),
              ],
            ),
            if (s.siteName.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(s.siteName,
                  style: const TextStyle(fontSize: 14, color: AppColors.ink)),
            ],
            const SizedBox(height: 8),
            Text('Service date: ${s.dateText}',
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}