import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/request_model.dart';
import '../../models/system_model.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

class ReportProblemScreen extends StatefulWidget {
  final String? systemId;
  const ReportProblemScreen({super.key, this.systemId});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final _detailsCtrl = TextEditingController();
  String? _selectedError;
  String? _systemId;

  static const _errorOptions = [
    'Temperature too high',
    'Temperature too low',
    'Humidity too high',
    'Humidity too low',
    'System not running',
    'Fault light blinking',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _systemId = widget.systemId;
  }

  @override
  void dispose() {
    _detailsCtrl.dispose();
    super.dispose();
  }

  SystemModel? _findSystem(SystemsProvider sp) =>
      sp.byId(_systemId) ?? (sp.all.isEmpty ? null : sp.all.first);

  void _sendRequest() {
    if (_selectedError == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select what is wrong.')),
      );
      return;
    }
    final sys = _findSystem(context.read<SystemsProvider>());
    if (sys == null) return;
    demoRequests.insert(
      0,
      ServiceRequest(
        id: 'REQ-${1000 + demoRequests.length + 1}',
        systemId: sys.id,
        systemName: sys.name,
        title: _selectedError!,
        description: _detailsCtrl.text.trim(),
        status: RequestStatus.open,
        isPlc: sys.isPlc,
        createdAt: DateTime.now(),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request sent to WIESPL service desk.')),
    );
    context.go('/hospital/requests');
  }

  @override
  Widget build(BuildContext context) {
    final sys = _findSystem(context.watch<SystemsProvider>());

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
          'Report a problem',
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
            // System pre-filled
            const Text('System',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.ground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                sys?.name ?? 'No system available',
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),

            // Error list
            const Text('What\'s wrong?',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 8),
            ..._errorOptions.map(_errorTile),
            const SizedBox(height: 20),

            // Details
            const Text('Details',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 8),
            TextField(
              controller: _detailsCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Add any extra info (optional)',
              ),
            ),
            const SizedBox(height: 20),

            // Photos
            const Text('Photos (optional)',
                style: TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _photoSlot()),
                const SizedBox(width: 8),
                Expanded(child: _photoSlot()),
                const SizedBox(width: 8),
                Expanded(child: _addPhotoSlot()),
              ],
            ),
            const SizedBox(height: 20),

            // What happens next
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.ground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What happens next',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'WIESPL service desk picks a technician and assigns your request. You will get an alert on every status change.',
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Send request
            ElevatedButton(
              onPressed: _sendRequest,
              child: const Text('Send request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorTile(String label) {
    final selected = _selectedError == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedError = label),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy900 : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.navy900 : AppColors.line,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? Colors.white : AppColors.muted,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  color: selected ? Colors.white : AppColors.ink,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoSlot() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.ground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line),
        ),
      ),
    );
  }

  Widget _addPhotoSlot() {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.line,
            width: 1.5,
          ),
        ),
        child: const Icon(Icons.add, color: AppColors.ink),
      ),
    );
  }
}