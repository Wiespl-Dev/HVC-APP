import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/mgmt_team_provider.dart';
import '../../theme/app_theme.dart';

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
      if (mounted) {
        context.read<MgmtTeamProvider>().loadTechnicians();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MgmtTeamProvider>();
    final technicians = provider.technicians;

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
      body: RefreshIndicator(
        onRefresh: () => provider.loadTechnicians(refresh: true),
        child: provider.teamLoading && technicians == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 220),
                  Center(child: CircularProgressIndicator()),
                ],
              )
            : provider.teamError != null && technicians == null
                ? _message([
                    Text(
                      provider.teamError!,
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () =>
                          provider.loadTechnicians(refresh: true),
                      child: const Text('Retry'),
                    ),
                  ])
                : technicians == null || technicians.isEmpty
                    ? _message([
                        const Text(
                          'No technicians found',
                          textAlign: TextAlign.center,
                        ),
                      ])
                    : ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: technicians.length,
                        itemBuilder: (context, index) {
                          final tech = technicians[index];

                          final name = tech.name.isEmpty
                              ? 'Not available'
                              : tech.name;

                          final mobile = tech.mobile.isEmpty
                              ? 'Not available'
                              : tech.mobile;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.line,
                              ),
                            ),
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.navy900,
                                child: Text(
                                  tech.name.trim().isEmpty
                                      ? '?'
                                      : tech.name.trim()[0].toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              title: Text(
                                name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  mobile,
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tech.active
                                          ? const Color(0xFFDCFCE7)
                                          : const Color(0xFFFEE2E2),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      tech.active ? 'Active' : 'Inactive',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: tech.active
                                            ? const Color(0xFF166534)
                                            : const Color(0xFF991B1B),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: AppColors.muted,
                                  ),
                                ],
                              ),
                              onTap: tech.id.isEmpty
                                  ? null
                                  : () => context.push(
                                        '/mgmt/team/${tech.id}',
                                      ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }

  Widget _message(List<Widget> children) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 100, 20, 20),
      children: children,
    );
  }
}