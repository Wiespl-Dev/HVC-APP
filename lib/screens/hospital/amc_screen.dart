import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';

class AmcScreen extends StatelessWidget {
  const AmcScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final systems = context.watch<SystemsProvider>().all;
    final hospital =
        context.watch<AuthProvider>().user?['hospital_name'] ?? '';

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
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: systems.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final s = systems[i];
            // Demo contract data
            final daysLeft = 45 + (i * 30);
            const visitsTotal = 4;
            final visitsDone = 1 + (i % 3);
            return Container(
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
                          s.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: daysLeft > 30
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$daysLeft days left',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: daysLeft > 30
                                ? const Color(0xFF166534)
                                : const Color(0xFFB45309),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${s.isPlc ? 'PLC' : 'Non-PLC'} · $hospital',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(Icons.event_outlined,
                          size: 18, color: AppColors.muted),
                      SizedBox(width: 6),
                      Text(
                        'Contract valid till 31 Mar 2027',
                        style:
                            TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.build_outlined,
                          size: 18, color: AppColors.muted),
                      const SizedBox(width: 6),
                      Text(
                        'Servicing visits: $visitsDone of $visitsTotal done',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.muted),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}