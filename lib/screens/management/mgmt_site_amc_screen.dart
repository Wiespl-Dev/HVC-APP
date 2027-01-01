import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/amc_model.dart';
import '../../providers/mgmt_amc_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

/// AMC contracts of one hospital.
class MgmtSiteAmcScreen extends StatefulWidget {
  final Hospital hospital;
  const MgmtSiteAmcScreen({super.key, required this.hospital});

  @override
  State<MgmtSiteAmcScreen> createState() => _MgmtSiteAmcScreenState();
}

class _MgmtSiteAmcScreenState extends State<MgmtSiteAmcScreen> {
  List<AmcModel>? _list;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final provider = context.read<MgmtAmcProvider>();
    if (_error != null) setState(() => _error = null);
    try {
      final list = await provider.contracts(widget.hospital);
      if (mounted) setState(() => _list = list);
    } catch (e) {
      if (mounted) setState(() => _error = MgmtAmcProvider.message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          widget.hospital.name.isEmpty
              ? 'Not available'
              : widget.hospital.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(onRefresh: _load, child: _body()),
      ),
    );
  }

  Widget _message(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 120, 16, 16),
        children: children,
      );

  Widget _body() {
    if (_error != null) {
      return _message([
        Text(_error!, textAlign: TextAlign.center),
        TextButton(onPressed: _load, child: const Text('Retry')),
      ]);
    }
    final list = _list;
    if (list == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      return _message(const [
        Text('No AMC found', textAlign: TextAlign.center),
      ]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) => _card(list[i]),
    );
  }

  Widget _card(AmcModel amc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                  amc.systemName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (amc.isActive == true)
                const StatusChip(
                  label: 'Active',
                  color: Color(0xFF166534),
                  bg: Color(0xFFDCFCE7),
                ),
              if (amc.isActive == false)
                const StatusChip(
                  label: 'Expired',
                  color: Color(0xFF991B1B),
                  bg: Color(0xFFFEE2E2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _row('Start date', amc.startText),
          _row('End date', amc.endText),
          _row('Days left', amc.daysLeftText),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ],
        ),
      );
}