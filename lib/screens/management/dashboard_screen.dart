import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/mgmt_dashboard_provider.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // label and field name in the server reply
  static const _faultFields = [
    ('Total', 'total_request'),
    ('Open', 'open'),
    ('Assigned', 'assigned'),
    ('Accepted', 'accepted'),
    ('In progress', 'in_progress'),
    ('Solved', 'solved'),
    ('Rejected', 'rejected'),
  ];
  static const _requestFields = [
    ('Total', 'total_request'),
    ('Open', 'open'),
    ('In progress', 'in_progress'),
    ('Solved', 'solved'),
    ('Rejected', 'rejected'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MgmtDashboardProvider>().loadCounts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<MgmtDashboardProvider>();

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
        child: RefreshIndicator(
          onRefresh: dashboard.loadCounts,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              ..._content(dashboard),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/mgmt/requests'),
                child: const Text('Open requests list'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(MgmtDashboardProvider dashboard) {
    final counts = dashboard.counts;

    if (counts.isEmpty && (dashboard.loading || !dashboard.loaded)) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    // An error is never shown as 0.
    if (dashboard.error != null) {
      return [
        const SizedBox(height: 80),
        Text(dashboard.error!, textAlign: TextAlign.center),
        TextButton(
          onPressed: dashboard.loadCounts,
          child: const Text('Retry'),
        ),
      ];
    }
    if (counts.isEmpty) {
      return const [Text('No numbers available', textAlign: TextAlign.center)];
    }

    return [
      _section('PLC system faults', counts[0], _faultFields),
      _section('Hospital reported', counts[1], _faultFields),
      _section('Non-PLC', counts[2], _faultFields),
      _section('General requests, PLC', counts[3], _requestFields),
      _section('General requests, Non-PLC', counts[4], _requestFields),
    ];
  }

  Widget _section(
    String title,
    Map<String, dynamic> data,
    List<(String, String)> fields,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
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
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (label, key) in fields)
                SizedBox(
                  width: 86,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                      const SizedBox(height: 4),
                      Text('${data[key] ?? '-'}', style: monoStyle(size: 22)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}