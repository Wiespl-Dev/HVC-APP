import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_card.dart';
import '../../widgets/sign_out_button.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isSystemUser = user?['type'] == 'SystemUser';

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Account',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ProfileCard(user: user),
            const SizedBox(height: 16),
            if (isSystemUser)
              _menuTile(Icons.history, 'My activity',
                  () => context.push('/hospital/activity'))
            else
              _menuTile(Icons.group_outlined, 'System users and activity',
                  () => context.push('/hospital/users')),
            _menuTile(
              Icons.edit_outlined,
              'Raise a change request',
              () => context.push('/hospital/change-request'),
            ),
            _menuTile(Icons.lock_outline, 'Change password', () {}),
            _menuTile(Icons.help_outline, 'FAQ', () {}),
            _menuTile(
                Icons.phone_outlined, 'Contact WIESPL service desk', () {}),
            _menuTile(
                Icons.description_outlined, 'Terms and privacy policy', () {}),
            const SizedBox(height: 12),
            const LogoutButton(),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(IconData icon, String label, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.navy900, size: 22),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            color: AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
        onTap: onTap,
      ),
    );
  }
}