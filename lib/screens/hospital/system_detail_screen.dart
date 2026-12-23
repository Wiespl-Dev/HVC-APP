import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';
import 'systems_screen.dart';

class SystemDetailScreen extends StatefulWidget {
  final String systemId;
  const SystemDetailScreen({super.key, required this.systemId});

  @override
  State<SystemDetailScreen> createState() => _SystemDetailScreenState();
}

class _SystemDetailScreenState extends State<SystemDetailScreen> {
  late SystemModel _system;

  @override
  void initState() {
    super.initState();
    _system = demoSystems.firstWhere(
      (s) => s.id == widget.systemId,
      orElse: () => demoSystems.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final chip = _system.fault
        ? StatusChip.systemFault()
        : (_system.running
            ? StatusChip.systemRunning()
            : StatusChip.systemStopped());

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _system.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Rename — to be implemented')),
              );
            },
            child: const Text('Rename', style: TextStyle(color: AppColors.sky)),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${_system.isPlc ? 'PLC' : 'Non-PLC'} · OT · City Hospital',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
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
                          style: TextStyle(
                              fontSize: 14, color: AppColors.muted)),
                      const Spacer(),
                      chip,
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _readingBlock(
                          label: 'Temperature',
                          value: '${_system.temp.toStringAsFixed(1)} °C',
                          set: 'Set ${_system.tempSet.toStringAsFixed(1)}',
                        ),
                      ),
                      Expanded(
                        child: _readingBlock(
                          label: 'Humidity',
                          value: '${_system.rh} %',
                          set: 'Set ${_system.rhSet}',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  context.push('/hospital/system/${_system.id}/control'),
              child: const Text('Open control panel'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.push('/hospital/report/${_system.id}'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.navy900),
                foregroundColor: AppColors.navy900,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Report a problem'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _readingBlock({
    required String label,
    required String value,
    required String set,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(value, style: monoStyle(size: 24)),
        const SizedBox(height: 2),
        Text(set, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }
}