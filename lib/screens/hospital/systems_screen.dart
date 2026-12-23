import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/systems_provider.dart';
import '../../widgets/status_chip.dart';

class SystemModel {
  final String id;
  final String name;
  final bool isPlc;
  final RequestStatus? status;
  final double temp;
  final double tempSet;
  final int rh;
  final int rhSet;
  final bool running;
  final bool fault;

  const SystemModel({
    required this.id,
    required this.name,
    required this.isPlc,
    required this.temp,
    required this.tempSet,
    required this.rh,
    required this.rhSet,
    this.running = true,
    this.fault = false,
    this.status,
  });
}

final demoSystems = <SystemModel>[
  const SystemModel(
    id: '1', name: 'OT-1', isPlc: true,
    temp: 21.4, tempSet: 21.0, rh: 52, rhSet: 50,
  ),
  const SystemModel(
    id: '2', name: 'OT-2', isPlc: true,
    temp: 20.8, tempSet: 21.0, rh: 48, rhSet: 50,
  ),
  const SystemModel(
    id: '3', name: 'OT-3', isPlc: false,
    temp: 22.1, tempSet: 22.0, rh: 55, rhSet: 55,
  ),
  const SystemModel(
    id: '4', name: 'ICU-1', isPlc: true,
    temp: 24.0, tempSet: 22.0, rh: 60, rhSet: 50, fault: true,
  ),
];

class SystemsScreen extends StatelessWidget {
  const SystemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<SystemsProvider>();
    final filtered = sp.filtered;

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'City Hospital',
          style: TextStyle(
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  _totalTile('Total', sp.total),
                  const SizedBox(width: 10),
                  _totalTile('Running', sp.runningCount),
                  const SizedBox(width: 10),
                  _totalTile('Faults', sp.faultsCount),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _filterChip(context, 'All', sp),
                  const SizedBox(width: 8),
                  _filterChip(context, 'PLC', sp),
                  const SizedBox(width: 8),
                  _filterChip(context, 'Non-PLC', sp),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final s = filtered[i];
                  return SystemCard(
                    system: s,
                    onTap: () => context.push('/hospital/system/${s.id}'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _totalTile(String label, int value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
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

  Widget _filterChip(BuildContext context, String label, SystemsProvider sp) {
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
    final chip = system.fault
        ? StatusChip.systemFault()
        : (system.running
            ? StatusChip.systemRunning()
            : StatusChip.systemStopped());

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
                chip,
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _reading(
                    label: 'Temperature',
                    value: '${system.temp.toStringAsFixed(1)} °C',
                    set: 'Set ${system.tempSet.toStringAsFixed(1)}',
                  ),
                ),
                Expanded(
                  child: _reading(
                    label: 'Humidity',
                    value: '${system.rh} %',
                    set: 'Set ${system.rhSet}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _reading({
    required String label,
    required String value,
    required String set,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 2),
        Text(value, style: monoStyle(size: 18)),
        Text(set, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }
}