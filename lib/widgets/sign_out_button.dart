import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LogoutButton extends StatefulWidget {
  const LogoutButton({super.key});

  @override
  State<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends State<LogoutButton> {
  bool _busy = false; // stops a second tap from calling the API again

  Future<void> _logout() async {
    setState(() => _busy = true);
    final auth = context.read<AuthProvider>();
    final router = GoRouter.of(context);

    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Do you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    if (yes == true) {
      await auth.logout(); // clears the session even if the API fails
      router.go('/sign-in'); // replaces the whole page stack
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFB91C1C),
        foregroundColor: Colors.white,
      ),
      onPressed: _busy ? null : _logout,
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
    );
  }
}