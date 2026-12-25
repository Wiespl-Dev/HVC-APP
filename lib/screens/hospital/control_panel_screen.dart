import 'package:material_ui/material_ui.dart';

/// Disabled for now: these are real operating theatres.
class ControlPanelScreen extends StatelessWidget {
  final String systemId;
  const ControlPanelScreen({super.key, required this.systemId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Control panel')),
      body: const Center(child: Text('Not available yet.')),
    );
  }
}