import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/mgmt_amc_provider.dart';
import '../../theme/app_theme.dart';
import 'mgmt_site_amc_screen.dart';

class MgmtAmcScreen extends StatefulWidget {
  const MgmtAmcScreen({super.key});

  @override
  State<MgmtAmcScreen> createState() => _MgmtAmcScreenState();
}

class _MgmtAmcScreenState extends State<MgmtAmcScreen> {
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MgmtAmcProvider>().loadHospitals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MgmtAmcProvider>();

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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: const InputDecoration(
                  hintText: 'Search hospital',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: provider.loadHospitals,
                child: _body(provider),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 100, 16, 16),
        children: children,
      );

  Widget _body(MgmtAmcProvider provider) {
    if (provider.error != null) {
      return _message([
        Text(provider.error!, textAlign: TextAlign.center),
        TextButton(
            onPressed: provider.loadHospitals, child: const Text('Retry')),
      ]);
    }
    final all = provider.hospitals;
    if (all == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final text = _search.trim().toLowerCase();
    final list =
        all.where((h) => h.name.toLowerCase().contains(text)).toList();
    if (list.isEmpty) {
      return _message(const [
        Text('No hospitals found', textAlign: TextAlign.center),
      ]);
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final hospital = list[i];
        return Card(
          color: Colors.white,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            title: Text(
                hospital.name.isEmpty ? 'Not available' : hospital.name),
            subtitle: Text(hospital.isPlc ? 'PLC' : 'Non-PLC'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MgmtSiteAmcScreen(hospital: hospital),
              ),
            ),
          ),
        );
      },
    );
  }
}