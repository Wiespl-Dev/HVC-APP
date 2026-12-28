import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/system_user_model.dart';
import '../../providers/system_users_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class SystemUsersScreen extends StatefulWidget {
  const SystemUsersScreen({super.key});

  @override
  State<SystemUsersScreen> createState() => _SystemUsersScreenState();
}

class _SystemUsersScreenState extends State<SystemUsersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<SystemUsersProvider>().loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final users = context.watch<SystemUsersProvider>();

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
        title: const Text(
          'System users',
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
          onRefresh: users.loadUsers,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: _content(users),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(SystemUsersProvider users) {
    if (users.all.isEmpty && (users.loading || !users.loaded)) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (users.error != null) {
      return [
        const SizedBox(height: 120),
        Text(users.error!, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: users.loadUsers,
          child: const Text('Retry'),
        ),
      ];
    }
    if (users.all.isEmpty) {
      return const [
        SizedBox(height: 120),
        Text(
          'No users found',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
      ];
    }
    return [
      for (final user in users.all) ...[
        _card(user),
        const SizedBox(height: 12),
      ],
    ];
  }

  Widget _card(SystemUserModel user) {
    final name = user.name.isEmpty ? 'Name not available' : user.name;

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
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (user.isActive == true)
                const StatusChip(
                  label: 'Active',
                  color: Color(0xFF166534),
                  bg: Color(0xFFDCFCE7),
                ),
              if (user.isActive == false)
                const StatusChip(
                  label: 'Inactive',
                  color: Color(0xFF475569),
                  bg: Color(0xFFE2E8F0),
                ),
            ],
          ),
          if (user.designation.isNotEmpty) _line(user.designation),
          if (user.email.isNotEmpty) _line(user.email),
          if (user.mobile.isNotEmpty) _line(user.mobile),
          if (user.id.isNotEmpty)
            TextButton(
              onPressed: () => context.push(
                '/hospital/users/${user.id}/activity',
                extra: name,
              ),
              child: const Text('See activity >'),
            ),
        ],
      ),
    );
  }

  Widget _line(String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      );
}