import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Shows the user saved at login. No API call is needed.
class ProfileCard extends StatelessWidget {
  final Map<String, dynamic>? user;
  const ProfileCard({super.key, required this.user});

  // TODO: confirm with the API guide where relative image paths are served from.
  static const _fileBaseUrl = 'https://system.server.wiespl.com/';

  String _value(String key) {
    final text = '${user?[key] ?? ''}'.trim();
    return text == 'null' ? '' : text;
  }

  @override
  Widget build(BuildContext context) {
    final type = _value('type');
    final isHospital = type == 'User' || type == 'SystemUser';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          _picture(_value('image'), Icons.person, 96),
          const SizedBox(height: 16),
          _row('Name', _value('name')),
          _row('Email', _value('email')),
          _row('Mobile', _value('mobile')),
          _row('Designation', _value('designation')),
          _row('User type', type),
          if (isHospital) ...[
            const Divider(height: 24, color: AppColors.line),
            _picture(_value('site_logo'), Icons.local_hospital, 64),
            const SizedBox(height: 12),
            _row('Hospital', _value('hospital_name')),
          ],
        ],
      ),
    );
  }

  /// Network picture, or a default icon if it is empty or fails to load.
  Widget _picture(String path, IconData fallback, double size) {
    final icon = Icon(fallback, size: size * 0.55, color: AppColors.navy900);

    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: AppColors.ground,
        child: path.isEmpty
            ? icon
            : Image.network(
                Uri.parse(_fileBaseUrl).resolve(path).toString(),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => icon,
              ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '-' : value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      );
}