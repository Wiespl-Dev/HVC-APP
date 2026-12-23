import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/sign_out_button.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final name = '${user?['name'] ?? ''}';
    final hospital = '${user?['hospital_name'] ?? 'Hospital'}';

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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.navy900,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initialsOf(name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hospital,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _menuTile(Icons.group_outlined, 'System users and activity', () {}),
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
            _menuTile(
              Icons.logout,
              'Sign out',
              () => confirmSignOut(context),
              color: const Color(0xFF991B1B),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(IconData icon, String label, VoidCallback onTap,
      {Color? color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.navy900, size: 22),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            color: color ?? AppColors.ink,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: color == null
            ? const Icon(Icons.chevron_right, color: AppColors.muted)
            : null,
        onTap: onTap,
      ),
    );
  }
}