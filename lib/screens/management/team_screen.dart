import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/mgmt_team_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key});

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MgmtTeamProvider>().loadTeam();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MgmtTeamProvider>();

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Team',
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
          onRefresh: provider.loadTeam,
          child: _body(provider),
        ),
      ),
    );
  }

  Widget _message(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 120, 16, 16),
        children: children,
      );

  Widget _body(MgmtTeamProvider provider) {
    final team = provider.team;

    if (provider.teamError != null) {
      return _message([
        Text(provider.teamError!, textAlign: TextAlign.center),
        TextButton(
            onPressed: provider.loadTeam, child: const Text('Retry')),
      ]);
    }
    if (team == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (team.isEmpty) {
      return _message(const [
        Text('No technicians found', textAlign: TextAlign.center),
      ]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: team.length,
      itemBuilder: (_, i) => _card(team[i]),
    );
  }

  Widget _card(Technician t) {
    final name = t.name.isEmpty ? 'Not available' : t.name;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: ListTile(
        onTap: () => context.push('/mgmt/team/${t.id}', extra: name),
        title: Text(
          name,
          style: const TextStyle(
              fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
        subtitle: Text(t.mobile.isEmpty ? 'Not available' : t.mobile),
        trailing: t.active
            ? const StatusChip(
                label: 'Active',
                color: Color(0xFF166534),
                bg: Color(0xFFDCFCE7))
            : const StatusChip(
                label: 'Inactive',
                color: Color(0xFF475569),
                bg: Color(0xFFE2E8F0)),
      ),
    );
  }
}