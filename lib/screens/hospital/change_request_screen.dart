import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/general_request_model.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class ChangeRequestScreen extends StatefulWidget {
  const ChangeRequestScreen({super.key});

  @override
  State<ChangeRequestScreen> createState() => _ChangeRequestScreenState();
}

class _ChangeRequestScreenState extends State<ChangeRequestScreen> {
  String? _systemId;
  String _type = 'Set-point';
  final _descCtrl = TextEditingController();

  static const _types = ['Set-point', 'MPIN', 'User', 'Rename'];

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final sys = context.read<SystemsProvider>().byId(_systemId);
    if (sys == null || _descCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a system and add a description.')),
      );
      return;
    }
    demoGeneralRequests.insert(
      0,
      GeneralRequest(
        id: 'GEN-${2000 + demoGeneralRequests.length + 1}',
        systemId: sys.id,
        systemName: sys.name,
        type: _type,
        description: _descCtrl.text.trim(),
        status: RequestStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Change request sent to WIESPL.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final systems = context.watch<SystemsProvider>().all;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Raise a change request',
          style: TextStyle(
            fontSize: 18,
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
            DropdownButtonFormField<String>(
              initialValue: _systemId,
              decoration: const InputDecoration(labelText: 'System'),
              items: systems
                  .map((s) => DropdownMenuItem(
                        value: s.id,
                        child: Text(s.name),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _systemId = v),
            ),
            const SizedBox(height: 14),
            const Text('Change type',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _types
                  .map((t) => ChoiceChip(
                        label: Text(t),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'What should change?',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Send request'),
            ),
          ],
        ),
      ),
    );
  }
}