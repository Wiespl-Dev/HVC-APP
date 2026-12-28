import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/activity_model.dart';
import '../../providers/user_activity_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class UserActivityScreen extends StatefulWidget {
  final String userId;
  final String title;
  const UserActivityScreen(
      {super.key, required this.userId, required this.title});

  @override
  State<UserActivityScreen> createState() => _UserActivityScreenState();
}

class _UserActivityScreenState extends State<UserActivityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() =>
      context.read<UserActivityProvider>().loadActivity(widget.userId);

  @override
  Widget build(BuildContext context) {
    final activity = context.watch<UserActivityProvider>();

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go('/hospital/account'),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: _content(activity),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(UserActivityProvider activity) {
    // Until the data belongs to this user, show only the spinner.
    final other = activity.userId != widget.userId;
    if (other ||
        (activity.all.isEmpty && (activity.loading || !activity.loaded))) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (activity.error != null) {
      return [
        const SizedBox(height: 120),
        Text(activity.error!, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(onPressed: _load, child: const Text('Retry')),
      ];
    }
    if (activity.all.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text(
          'No requests found',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ];
    }
    return [
      for (final item in activity.all) ...[
        _card(item),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget? _chip(int? status) => switch (status) {
        0 => const StatusChip(
            label: 'Pending',
            color: Color(0xFFB45309),
            bg: Color(0xFFFEF3C7)),
        1 => const StatusChip(
            label: 'Rejected',
            color: Color(0xFF991B1B),
            bg: Color(0xFFFEE2E2)),
        2 => const StatusChip(
            label: 'Accepted',
            color: Color(0xFF0F766E),
            bg: Color(0xFFCCFBF1)),
        3 => const StatusChip(
            label: 'Completed',
            color: Color(0xFF166534),
            bg: Color(0xFFDCFCE7)),
        _ => null,
      };

  Widget _card(ActivityModel item) {
    const small = TextStyle(fontSize: 13, color: AppColors.muted);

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
                  item.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ?_chip(item.status),
            ],
          ),
          if (item.systemName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(item.systemName, style: small),
          ],
          if (item.dateText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(item.dateText, style: small),
          ],
        ],
      ),
    );
  }
}