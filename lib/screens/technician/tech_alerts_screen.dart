import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';

class _AlertItem {
  final String title;
  final String message;
  final Color bg;
  final Color fg;

  const _AlertItem(this.title, this.message, this.bg, this.fg);
}

class TechAlertsScreen extends StatelessWidget {
  const TechAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const alerts = <_AlertItem>[
      _AlertItem(
        'New assignment',
        'REQ-1002 (OT-2) has been assigned to you.',
        Color(0xFFDBEAFE),
        Color(0xFF1E40AF),
      ),
      _AlertItem(
        'Reminder',
        'REQ-1003 (ICU-1) is in progress — please update status.',
        Color(0xFFFEF3C7),
        Color(0xFFB45309),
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