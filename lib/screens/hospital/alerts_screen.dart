import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/alert_model.dart';
import '../../providers/alerts_provider.dart';
import '../../theme/app_theme.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AlertsProvider>().loadAlerts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<AlertsProvider>();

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
        child: RefreshIndicator(
          onRefresh: alerts.loadAlerts,
          child: _body(alerts),
        ),
      ),
    );
  }

  Widget _body(AlertsProvider alerts) {
    if (alerts.all.isEmpty && (alerts.loading || !alerts.loaded)) {
      return const Center(child: CircularProgressIndicator());
    }
    if (alerts.error != null) {
      return _message([
        Text(alerts.error!, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: alerts.loadAlerts,
          child: const Text('Retry'),
        ),
      ]);
    }
    if (alerts.all.isEmpty) {
      return _message(const [
        Text(
          'No alerts yet',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ]);
    }
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: alerts.all.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _card(alerts.all[i]),
    );
  }

  // A scrollable page, so pull down to refresh still works.
  Widget _message(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 140, 16, 16),
        children: children,
      );

  Widget _card(AlertModel alert) {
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
          Row(
            children: [
              Expanded(
                child: Text(
                  alert.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        alert.isUnread ? FontWeight.w700 : FontWeight.w400,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (alert.isUnread)
                const Icon(Icons.circle, size: 9, color: AppColors.sky),
            ],
          ),
          if (alert.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(alert.description,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ],
          const SizedBox(height: 6),
          Text(alert.dateText,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }
}