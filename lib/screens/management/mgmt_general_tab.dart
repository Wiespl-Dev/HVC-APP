import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/mgmt_general_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class MgmtGeneralTab extends StatefulWidget {
  const MgmtGeneralTab({super.key});

  @override
  State<MgmtGeneralTab> createState() => _MgmtGeneralTabState();
}

class _MgmtGeneralTabState extends State<MgmtGeneralTab> {
  bool _isPlc = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() => context.read<MgmtGeneralProvider>().load(_isPlc);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MgmtGeneralProvider>();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final plc in [true, false])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(plc ? 'PLC' : 'Non-PLC'),
                  selected: _isPlc == plc,
                  onSelected: (_) {
                    setState(() => _isPlc = plc);
                    if (provider.list(plc) == null) provider.load(plc);
                  },
                ),
              ),
          ],
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: _body(provider.list(_isPlc), provider.error(_isPlc)),
          ),
        ),
      ],
    );
  }

  Widget _message(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
        children: children,
      );

  Widget _body(List<GeneralItem>? list, String? error) {
    if (error != null) {
      return _message([
        Text(error, textAlign: TextAlign.center),
        TextButton(onPressed: _load, child: const Text('Retry')),
      ]);
    }
    if (list == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      return _message(const [
        Text('No general requests', textAlign: TextAlign.center),
      ]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) => _card(list[i]),
    );
  }

  // These numbers are different from the job numbers.
  Widget? _chip(int? status) => switch (status) {
        0 => const StatusChip(
            label: 'Open',
            color: Color(0xFFB45309),
            bg: Color(0xFFFEF3C7)),
        1 => const StatusChip(
            label: 'Rejected',
            color: Color(0xFF991B1B),
            bg: Color(0xFFFEE2E2)),
        2 => const StatusChip(
            label: 'In progress',
            color: Color(0xFF6B21A8),
            bg: Color(0xFFF3E8FF)),
        3 => const StatusChip(
            label: 'Solved',
            color: Color(0xFF166534),
            bg: Color(0xFFDCFCE7)),
        _ => null,
      };

  Widget _card(GeneralItem item) {
    String text(String value) => value.isEmpty ? 'Not available' : value;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                  item.info.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ?_chip(item.info.status),
            ],
          ),
          const SizedBox(height: 6),
          Text('${text(item.siteName)} · ${text(item.info.systemName)}',
              style: const TextStyle(fontSize: 14, color: AppColors.ink)),
          if (item.info.dateText.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(item.info.dateText,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          ],
        ],
      ),
    );
  }
}