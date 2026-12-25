import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/system_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class SystemsScreen extends StatefulWidget {
  const SystemsScreen({super.key});

  @override
  State<SystemsScreen> createState() => _SystemsScreenState();
}

class _SystemsScreenState extends State<SystemsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SystemsProvider>().loadSystems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SystemsProvider>();
    final hospital =
        '${context.watch<AuthProvider>().user?['hospital_name'] ?? ''}';

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          hospital,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: AppColors.navy900),
            onPressed: () => context.go('/hospital/alerts'),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: sp.loadSystems,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: _content(sp),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(SystemsProvider sp) {
    if (sp.all.isEmpty && (sp.loading || !sp.loaded)) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (sp.error != null) {
      return [
        const SizedBox(height: 120),
        Text(sp.error!, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: sp.loadSystems,
          child: const Text('Retry'),
        ),
      ];
    }
    if (sp.all.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text('No systems found.', textAlign: TextAlign.center),
      ];
    }

    return [
      Row(
        children: [
          _totalTile('Total', sp.total),
          const SizedBox(width: 10),
          _totalTile('Running', sp.runningCount),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          _filterChip('All', sp),
          const SizedBox(width: 8),
          _filterChip('PLC', sp),
          const SizedBox(width: 8),
          _filterChip('Non-PLC', sp),
        ],
      ),
      const SizedBox(height: 12),
      for (final system in sp.filtered) ...[
        SystemCard(
          system: system,
          onTap: () => context.push('/hospital/system/${system.id}'),
        ),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _totalTile(String label, int value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const SizedBox(height: 4),
            Text('$value', style: monoStyle(size: 22)),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, SystemsProvider sp) {
    final selected = sp.filter == label;
    return GestureDetector(
      onTap: () => sp.setFilter(label),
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

class SystemCard extends StatelessWidget {
  final SystemModel system;
  final VoidCallback onTap;

  const SystemCard({super.key, required this.system, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
                    system.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                system.isOn
                    ? StatusChip.systemRunning()
                    : StatusChip.systemStopped(),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _reading('Temperature', system.temperatureText),
                _reading('Humidity', system.humidityText),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _reading(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 2),
          Text(value, style: monoStyle(size: 18)),
        ],
      ),
    );
  }
}