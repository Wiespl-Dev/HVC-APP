import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/systems_provider.dart';
import '../../services/change_request_service.dart';
import '../../theme/app_theme.dart';

class ChangeRequestScreen extends StatefulWidget {
  const ChangeRequestScreen({super.key});

  @override
  State<ChangeRequestScreen> createState() => _ChangeRequestScreenState();
}

class _ChangeRequestScreenState extends State<ChangeRequestScreen> {
  // Only these two types. Never add temperature or humidity here.
  static const _rename = 'rename_system';
  static const _mpin = 'system_mpin';

  final _nameCtrl = TextEditingController();
  String? _systemId;
  String _type = _rename;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final systems = context.read<SystemsProvider>();
      if (systems.all.isEmpty) systems.loadSystems();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _show(ScaffoldMessengerState messenger, String text) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  void _close() =>
      context.canPop() ? context.pop() : context.go('/hospital/account');

  Future<void> _submit() async {
    if (_sending) return;
    final messenger = ScaffoldMessenger.of(context);
    final system = context.read<SystemsProvider>().byId(_systemId);
    final name = _nameCtrl.text.trim();

    if (system == null) return _show(messenger, 'Please choose the system.');
    if (_type == _rename && name.isEmpty) {
      return _show(messenger, 'Please enter the new system name.');
    }

    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    final result = await sendChangeRequest(
      auth: context.read<AuthProvider>(),
      systemId: system.id,
      requestType: _type,
      description: _type == _rename ? name : 'Request for mpin',
    );
    if (!mounted) return;
    setState(() => _sending = false);

    _show(messenger, result.message);
    if (result.sent) _close();
  }

  @override
  Widget build(BuildContext context) {
    final systems = context.watch<SystemsProvider>();

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: AppColors.ink),
            onPressed: _sending ? null : _close,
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
              _systemField(systems),
              const SizedBox(height: 14),
              const Text('Change type',
                  style: TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _chip('Rename system', _rename),
                  _chip('Reset MPIN', _mpin),
                ],
              ),
              const SizedBox(height: 14),
              if (_type == _rename)
                TextField(
                  controller: _nameCtrl,
                  maxLength: 50,
                  enabled: !_sending,
                  decoration:
                      const InputDecoration(labelText: 'New system name'),
                )
              else
                const Text('WIESPL will reset the MPIN of this system.'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _sending ? null : _submit,
                child: _sending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Send request'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, String type) => ChoiceChip(
        label: Text(label),
        selected: _type == type,
        onSelected: _sending ? null : (_) => setState(() => _type = type),
      );

  Widget _systemField(SystemsProvider systems) {
    if (systems.all.isEmpty) {
      if (systems.error != null) {
        return Column(
          children: [
            Text(systems.error!, textAlign: TextAlign.center),
            TextButton(
              onPressed: systems.loadSystems,
              child: const Text('Retry'),
            ),
          ],
        );
      }
      if (systems.loading || !systems.loaded) {
        return const Center(child: CircularProgressIndicator());
      }
      return const Text('No systems found.');
    }
    return DropdownButtonFormField<String>(
      initialValue: systems.byId(_systemId)?.id,
      decoration: const InputDecoration(labelText: 'System'),
      items: systems.all
          .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
          .toList(),
      onChanged: _sending ? null : (v) => setState(() => _systemId = v),
    );
  }
}