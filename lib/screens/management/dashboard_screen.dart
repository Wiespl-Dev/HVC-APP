import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/requests_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<RequestsProvider>();
    final plc = rp.countPlc();
    final nonPlc = rp.countNonPlc();
    final open = rp.countOpen();
    final active = rp.countActive();
    final solved = rp.countSolved();
    final pending = rp.countPending();

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Service requests',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _statCard('PLC', plc, AppColors.navy900)),
                const SizedBox(width: 10),
                Expanded(
                    child: _statCard('Non-PLC', nonPlc, AppColors.sky)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statCard('Open', open, const Color(0xFFB45309)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard('In progress', active, const Color(0xFF6B21A8)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statCard('Solved', solved, const Color(0xFF166534)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _statCard('Pending', pending, const Color(0xFF991B1B)),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick actions',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.go('/mgmt/requests'),
              child: const Text('Open requests list'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => context.push('/mgmt/create-non-plc'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: AppColors.navy900),
                foregroundColor: AppColors.navy900,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Create a non-PLC request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: monoStyle(size: 24, color: color),
          ),
        ],
      ),
    );
  }
}