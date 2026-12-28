import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/amc_model.dart';
import '../../providers/amc_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class AmcScreen extends StatefulWidget {
  const AmcScreen({super.key});

  @override
  State<AmcScreen> createState() => _AmcScreenState();
}

class _AmcScreenState extends State<AmcScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    final amcs = context.read<AmcProvider>();
    final systems = context.read<SystemsProvider>();
    // SystemUser needs the systems list to filter the contracts.
    if (context.read<AuthProvider>().user?['type'] == 'SystemUser') {
      await systems.loadSystems();
    }
    await amcs.loadAmcs();
  }

  @override
  Widget build(BuildContext context) {
    final amcs = context.watch<AmcProvider>();
    final systems = context.watch<SystemsProvider>();
    final isSystemUser =
        context.watch<AuthProvider>().user?['type'] == 'SystemUser';

    var list = amcs.all;
    if (isSystemUser) {
      final ids = systems.all.map((s) => s.id).toSet();
      list = list.where((a) => ids.contains(a.systemId)).toList();
    }
    final error = amcs.error ?? (isSystemUser ? systems.error : null);
    final waiting = (!amcs.loaded && error == null) ||
        (list.isEmpty && (amcs.loading || (isSystemUser && systems.loading)));

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'AMC',
          style: TextStyle(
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
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: _content(list, waiting, error),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(List<AmcModel> list, bool waiting, String? error) {
    if (waiting) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (error != null) {
      return [
        const SizedBox(height: 120),
        Text(error, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _load, child: const Text('Retry')),
      ];
    }
    if (list.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text(
          'No AMC found',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ];
    }
    return [
      for (final amc in list) ...[
        _card(amc),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _card(AmcModel amc) {
    final active = amc.isActive;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  amc.systemName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (active == true)
                const StatusChip(
                  label: 'Active',
                  color: Color(0xFF166534),
                  bg: Color(0xFFDCFCE7),
                ),
              if (active == false)
                const StatusChip(
                  label: 'Expired',
                  color: Color(0xFF991B1B),
                  bg: Color(0xFFFEE2E2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _row('Start date', amc.startText),
          _row('End date', amc.endText),
          _row('Days left', amc.daysLeftText),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ],
        ),
      );
}