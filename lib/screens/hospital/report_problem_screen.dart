import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/hospital_requests_provider.dart';
import '../../providers/systems_provider.dart';
import '../../theme/app_theme.dart';

class ReportProblemScreen extends StatefulWidget {
  final String? systemId;
  const ReportProblemScreen({super.key, this.systemId});

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  final _detailsCtrl = TextEditingController();
  List<ProblemOption>? _problems;
  String? _problemsError;
  int? _errorId;
  String? _chosenSystemId;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final systems = context.read<SystemsProvider>();
      if (!systems.loaded) systems.loadSystems();
      _loadProblems();
    });
  }

  @override
  void dispose() {
    _detailsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProblems() async {
    setState(() => _problemsError = null);
    try {
      final list =
          await context.read<HospitalRequestsProvider>().fetchProblems();
      if (mounted) setState(() => _problems = list);
    } catch (e) {
      if (mounted) setState(() => _problemsError = '$e');
    }
  }

  void _show(ScaffoldMessengerState messenger, String text) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _send() async {
    if (_sending) return;
    final systems = context.read<SystemsProvider>();
    final requests = context.read<HospitalRequestsProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    // Never pick a system for the user.
    final system =
        systems.byId(widget.systemId) ?? systems.byId(_chosenSystemId);
    final errorId = _errorId;

    if (system == null) return _show(messenger, 'Please choose the system.');
    if (errorId == null) {
      return _show(messenger, 'Please select what is wrong.');
    }

    FocusScope.of(context).unfocus();
    setState(() => _sending = true);
    final error = await requests.sendReport(
      system: system,
      errorId: errorId,
      comment: _detailsCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _sending = false);

    if (error != null) return _show(messenger, error);
    _show(messenger, 'Request sent to WIESPL');
    requests.loadRequests();
    router.go('/hospital/requests');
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
            onPressed: _sending ? null : () => context.pop(),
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
              _label('System'),
              _systemField(systems),
              const SizedBox(height: 20),
              _label('What\'s wrong?'),
              ..._problemList(),
              const SizedBox(height: 20),
              _label('Details'),
              TextField(
                controller: _detailsCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Add any extra info (optional)',
                ),
              ),
              const SizedBox(height: 20),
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
                      'WIESPL service desk picks a technician and assigns '
                      'your request. You will get an alert on every status '
                      'change.',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _sending ? null : _send,
                child: Text(_sending ? 'Sending...' : 'Send request'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      );

  Widget _retry(String message, VoidCallback onRetry) => Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      );

  Widget _systemField(SystemsProvider systems) {
    final fixed = systems.byId(widget.systemId);
    if (fixed != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.ground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.line),
        ),
        child: Text(
          fixed.name,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      );
    }
    if (systems.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (systems.error != null) {
      return _retry(systems.error!, systems.loadSystems);
    }
    return DropdownButtonFormField<String>(
      initialValue: _chosenSystemId,
      isExpanded: true,
      decoration: const InputDecoration(hintText: 'Choose the system'),
      items: systems.all
          .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
          .toList(),
      onChanged: (v) => setState(() => _chosenSystemId = v),
    );
  }

  List<Widget> _problemList() {
    if (_problemsError != null) {
      return [_retry(_problemsError!, _loadProblems)];
    }
    final problems = _problems;
    if (problems == null) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (problems.isEmpty) return const [Text('No problem types found.')];
    return problems.map(_errorTile).toList();
  }

  Widget _errorTile(ProblemOption problem) {
    final selected = _errorId == problem.id;
    return GestureDetector(
      onTap: () => setState(() => _errorId = problem.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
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
                problem.name,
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
}