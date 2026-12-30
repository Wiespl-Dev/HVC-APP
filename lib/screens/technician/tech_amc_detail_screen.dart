import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/amc_service_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tech_amc_provider.dart';
import '../../services/job_action_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/amc_comments.dart';
import 'tech_amc_screen.dart';

class TechAmcDetailScreen extends StatefulWidget {
  final String serviceId;
  const TechAmcDetailScreen({super.key, required this.serviceId});

  @override
  State<TechAmcDetailScreen> createState() => _TechAmcDetailScreenState();
}

class _TechAmcDetailScreenState extends State<TechAmcDetailScreen> {
  int _refresh = 0;
  bool _sendingStatus = false;
  bool _sendingComment = false;

  bool get _sending => _sendingStatus || _sendingComment;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final amc = context.read<TechAmcProvider>();
      if (!amc.loaded) amc.loadServices();
    });
  }

  Future<void> _reload() async {
    if (_sending) return;
    await context.read<TechAmcProvider>().loadServices();
    if (mounted) setState(() => _refresh++);
  }

  /// AMC numbers: 1 accept, 3 reject, 4 hold, 5 start or resume.
  Future<void> _changeStatus(AmcServiceModel service, int status) async {
    if (_sending) return;
    setState(() => _sendingStatus = true); // blocks a second tap at once
    final auth = context.read<AuthProvider>();
    final amc = context.read<TechAmcProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final body = <String, Object>{'status': status};

    if (status == 3) {
      final reason = await showDialog<String>(
        context: context,
        builder: (_) => const _RejectDialog(),
      );
      if (!mounted) return;
      if (reason == null) {
        setState(() => _sendingStatus = false);
        return;
      }
      body['reason'] = reason;
    }

    final error =
        await postJobAction(auth, 'service/${service.id}/status', body);
    if (!mounted) return;
    messenger.showSnackBar(
        SnackBar(content: Text(error ?? 'Service status updated.')));

    // Always show what the server has now.
    await amc.loadServices();
    if (mounted) setState(() => _sendingStatus = false);
  }

  @override
  Widget build(BuildContext context) {
    final amc = context.watch<TechAmcProvider>();
    final service = amc.byId(widget.serviceId);

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        backgroundColor: AppColors.ground,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.ink),
            onPressed: _sending
                ? null
                : () => context.canPop()
                    ? context.pop()
                    : context.go('/tech/amc'),
          ),
          title: const Text(
            'AMC service',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: service == null
                  ? _missing(amc)
                  : [
                      _details(service),
                      if (amc.error != null) ...[
                        const SizedBox(height: 12),
                        Text(amc.error!, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: _sending ? null : _reload,
                          child: const Text('Retry'),
                        ),
                      ],
                      ..._buttons(service, amc.loading),
                      // No comment can be sent while the status is sending.
                      AbsorbPointer(
                        absorbing: _sendingStatus,
                        child: AmcComments(
                          key: ValueKey(service.id),
                          serviceId: service.id,
                          refresh: _refresh,
                          onSending: (v) =>
                              setState(() => _sendingComment = v),
                        ),
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _missing(TechAmcProvider amc) {
    if (amc.loading || !amc.loaded) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    return [
      const SizedBox(height: 120),
      Text(amc.error ?? 'Service not found', textAlign: TextAlign.center),
      if (amc.error != null)
        TextButton(onPressed: _reload, child: const Text('Retry')),
    ];
  }

  List<Widget> _buttons(AmcServiceModel s, bool loading) {
    final busy = _sending || loading;

    Widget main(String label, int status) => ElevatedButton(
          onPressed: busy ? null : () => _changeStatus(s, status),
          child: _sendingStatus
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(label),
        );

    final buttons = switch (s.status) {
      0 => [
          main('Accept', 1),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: busy ? null : () => _changeStatus(s, 3),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: const Color(0xFF991B1B),
              side: const BorderSide(color: Color(0xFF991B1B)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Reject'),
          ),
        ],
      1 => [main('Start', 5)],
      5 => [main('Put on hold', 4)],
      4 => [main('Resume', 5)],
      _ => <Widget>[], // Completed and Rejected: no buttons
    };

    if (buttons.isEmpty) return const [];
    return [const SizedBox(height: 16), ...buttons];
  }

  Widget _details(AmcServiceModel s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.systemName.isEmpty ? 'System not available' : s.systemName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ?amcStatusChip(s.status),
            ],
          ),
          const SizedBox(height: 12),
          _row('Hospital', s.siteName),
          _row('Service date', s.dateText),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value.isEmpty ? 'Not available' : value,
                textAlign: TextAlign.end,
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

class _RejectDialog extends StatefulWidget {
  const _RejectDialog();

  @override
  State<_RejectDialog> createState() => _RejectDialogState();
}

class _RejectDialogState extends State<_RejectDialog> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _ctrl.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = 'Please write the reason');
      return;
    }
    Navigator.pop(context, reason);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject this service?'),
      content: TextField(
        controller: _ctrl,
        maxLines: 3,
        decoration: InputDecoration(labelText: 'Reason', errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Reject')),
      ],
    );
  }
}