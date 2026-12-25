import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class SystemDetailScreen extends StatelessWidget {
  final String systemId;
  const SystemDetailScreen({super.key, required this.systemId});

  @override
  Widget build(BuildContext context) {
    final system = context.watch<SystemsProvider>().byId(systemId);
    final hospital =
        '${context.watch<AuthProvider>().user?['hospital_name'] ?? ''}';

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
          system?.name ?? 'System',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: system == null
            ? const Center(child: Text('System not found.'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '${system.isPlc ? 'PLC' : 'Non-PLC'} · $hospital',
                    style:
                        const TextStyle(fontSize: 13, color: AppColors.muted),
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
                      children: [
                        Row(
                          children: [
                            const Text('Status',
                                style: TextStyle(
                                    fontSize: 14, color: AppColors.muted)),
                            const Spacer(),
                            system.isOn
                                ? StatusChip.systemRunning()
                                : StatusChip.systemStopped(),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _reading('Temperature', system.temperatureText),
                            _reading('Humidity', system.humidityText),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () =>
                        context.push('/hospital/report/${system.id}'),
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

  Widget _reading(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 4),
          Text(value, style: monoStyle(size: 22)),
        ],
      ),
    );
  }
}