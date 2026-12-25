import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/request_model.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class CreateNonPlcScreen extends StatefulWidget {
  const CreateNonPlcScreen({super.key});

  @override
  State<CreateNonPlcScreen> createState() => _CreateNonPlcScreenState();
}

class _CreateNonPlcScreenState extends State<CreateNonPlcScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _systemId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _create() {
    final sys = context.read<SystemsProvider>().byId(_systemId);
    if (sys == null || _titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a system and enter a title.')),
      );
      return;
    }
    demoRequests.insert(
      0,
      ServiceRequest(
        id: 'REQ-${1000 + demoRequests.length + 1}',
        systemId: sys.id,
        systemName: sys.name,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        status: RequestStatus.open,
        isPlc: false,
        createdAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Non-PLC request created.')),
    );
    context.go('/mgmt/requests');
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
          'Create non-PLC request',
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
                        child: Text(
                            '${s.name} (${s.isPlc ? 'PLC' : 'Non-PLC'})'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _systemId = v),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _create,
              child: const Text('Create request'),
            ),
          ],
        ),
      ),
    );
  }
}