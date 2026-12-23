import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';

class _AlertItem {
  final String title;
  final String message;
  final Color bg;
  final Color fg;

  const _AlertItem(this.title, this.message, this.bg, this.fg);
}

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const alerts = <_AlertItem>[
      _AlertItem(
        'Fault detected',
        'ICU-1 fault light blinking continuously.',
        Color(0xFFFEE2E2),
        Color(0xFF991B1B),
      ),
      _AlertItem(
        'Technician assigned',
        'Ravi Kumar assigned to REQ-1002 (OT-2).',
        Color(0xFFDBEAFE),
        Color(0xFF1E40AF),
      ),
      _AlertItem(
        'Set-point request approved',
        'OT-3 humidity set to 60 % is now applied.',
        Color(0xFFDCFCE7),
        Color(0xFF166534),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Alerts',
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
          itemCount: alerts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final a = alerts[i];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: a.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: a.fg,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    a.message,
                    style: const TextStyle(fontSize: 13, color: AppColors.ink),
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