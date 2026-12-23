import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'More',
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
            _menuTile(
              Icons.add_circle_outline,
              'Create non-PLC request',
              () => context.push('/mgmt/create-non-plc'),
            ),
            _menuTile(Icons.notifications_none, 'Alerts', () {}),
            _menuTile(Icons.person_outline, 'Account', () {}),
            _menuTile(Icons.help_outline, 'FAQ', () {}),
            const SizedBox(height: 12),
            _menuTile(
              Icons.logout,
              'Sign out',
              () => context.go('/sign-in'),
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