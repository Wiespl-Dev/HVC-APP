import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/amc_service_model.dart';
import '../../providers/tech_amc_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/amc_comments.dart';
import 'tech_amc_screen.dart';

class TechAmcDetailScreen extends StatefulWidget {
  final String serviceId;
  const TechAmcDetailScreen({super.key, required this.serviceId});

  @override
  State<TechAmcDetailScreen> createState() => _TechAmcDetailScreenState();
}

class _TechAmcDetailScreenState extends State<TechAmcDetailScreen> {
  int _refresh = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final amc = context.read<TechAmcProvider>();
      if (!amc.loaded) amc.loadServices();
    });
  }

  Future<void> _reload() async {
    if (_sending) return;
    await context.read<TechAmcProvider>().loadServices();
    if (mounted) setState(() => _refresh++);
  }

  @override
  Widget build(BuildContext context) {
    final amc = context.watch<TechAmcProvider>();
    final service = amc.byId(widget.serviceId);

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: AppColors.ground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.ink),
            onPressed: _sending
                ? null
                : () => context.canPop()
                    ? context.pop()
                    : context.go('/tech/amc'),
          ),
          title: const Text(
            'AMC service',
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
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: service == null
                  ? _missing(amc)
                  : [
                      _details(service),
                      // Only for a service from this technician's list.
                      AmcComments(
                        key: ValueKey(service.id),
                        serviceId: service.id,
                        refresh: _refresh,
                        onSending: (v) => setState(() => _sending = v),
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _missing(TechAmcProvider amc) {
    if (amc.loading || !amc.loaded) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    return [
      const SizedBox(height: 120),
      Text(amc.error ?? 'Service not found', textAlign: TextAlign.center),
      if (amc.error != null)
        TextButton(onPressed: _reload, child: const Text('Retry')),
    ];
  }

  Widget _details(AmcServiceModel s) {
    return Container(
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
              Expanded(
                child: Text(
                  s.systemName.isEmpty ? 'System not available' : s.systemName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ?amcStatusChip(s.status),
            ],
          ),
          const SizedBox(height: 12),
          _row('Hospital', s.siteName),
          _row('Service date', s.dateText),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value.isEmpty ? 'Not available' : value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      );
}