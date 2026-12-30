import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../services/job_action_service.dart';
import '../theme/app_theme.dart';

class _Comment {
  final String text;
  final String name;
  final DateTime? createdAt;
  const _Comment(this.text, this.name, this.createdAt);

  // Only the technician's name is read, never the email.
  factory _Comment.fromJson(Map<String, dynamic> json) {
    final technician = json['technician'];
    return _Comment(
      '${json['comment'] ?? ''}'.trim(),
      technician is Map ? '${technician['name'] ?? ''}'.trim() : '',
      DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }

  String get dateText {
    final d = createdAt;
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final half = d.hour < 12 ? 'AM' : 'PM';
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute $half';
  }
}

/// Comments of one AMC service, with a box to add one.
class AmcComments extends StatefulWidget {
  final String serviceId;
  final int refresh; // a new number loads the comments again
  final ValueChanged<bool> onSending;
  const AmcComments({
    super.key,
    required this.serviceId,
    required this.refresh,
    required this.onSending,
  });

  @override
  State<AmcComments> createState() => _AmcCommentsState();
}

class _AmcCommentsState extends State<AmcComments> {
  final _ctrl = TextEditingController();
  List<_Comment> _comments = [];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(AmcComments old) {
    super.didUpdateWidget(old);
    if (old.refresh != widget.refresh) _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    setState(() {
      _loading = true;
      _error = null;
    });

    List<_Comment> result = [];
    String? error;
    try {
      final res = await http
          .get(
            Uri.parse(
                'https://system.server.wiespl.com/api/amc-service-comments/'
                '${Uri.encodeComponent(widget.serviceId)}'),
            headers: auth.authHeaders,
          )
          .timeout(const Duration(seconds: 30));
      if (res.statusCode == 401) {
        await auth.clearSession();
        return;
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data['status'] == 401) {
        await auth.clearSession();
        return;
      }
      if (res.statusCode == 200 && data['status'] == 200) {
        final oldest = DateTime(1970);
        result = (data['results'] as List)
            .map((e) => _Comment.fromJson(e as Map<String, dynamic>))
            .where((c) => c.text.isNotEmpty)
            .toList()
          ..sort((a, b) =>
              (b.createdAt ?? oldest).compareTo(a.createdAt ?? oldest));
      } else if (!res.body.contains('No data available')) {
        error = 'Could not load comments.';
      }
    } on TimeoutException {
      error = 'The server took too long. Please try again.';
    } on http.ClientException {
      error = 'No internet connection. Please try again.';
    } catch (_) {
      error = 'Could not load comments.';
    }

    if (!mounted) return;
    setState(() {
      _comments = result;
      _error = error;
      _loading = false;
    });
  }

  Future<void> _add() async {
    if (_sending) return;
    final messenger = ScaffoldMessenger.of(context);
    final comment = _ctrl.text.trim();
    if (comment.length < 3) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Please write 3 or more letters.')));
      return;
    }

    setState(() => _sending = true); // blocks a second tap at once
    widget.onSending(true);
    FocusScope.of(context).unfocus();

    final error = await postJobAction(
      context.read<AuthProvider>(),
      'amc-service-comments/store',
      {
        'amc_service_id':
            int.tryParse(widget.serviceId) ?? widget.serviceId,
        'comment': comment,
      },
    );
    if (!mounted) return;
    if (error == null) _ctrl.clear(); // on failure the text stays
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Comment added.')));

    await _load(); // show what the server has now
    if (!mounted) return;
    setState(() => _sending = false);
    widget.onSending(false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comments',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _ctrl,
            enabled: !_sending,
            minLines: 1,
            maxLines: 4,
            decoration: const InputDecoration(hintText: 'Write a comment'),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _sending ? null : _add,
            child: _sending
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Send'),
          ),
          ..._content(),
        ],
      ),
    );
  }

  List<Widget> _content() {
    const muted = TextStyle(fontSize: 12, color: AppColors.muted);

    if (_loading) {
      return const [
        SizedBox(height: 12),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (_error != null) {
      return [
        const SizedBox(height: 12),
        Text(_error!),
        TextButton(onPressed: _load, child: const Text('Retry')),
      ];
    }
    if (_comments.isEmpty) {
      return const [
        SizedBox(height: 12),
        Text('No comments yet', style: TextStyle(color: AppColors.muted)),
      ];
    }
    return [
      for (final c in _comments) ...[
        const SizedBox(height: 14),
        Text(
          [c.name, c.dateText].where((t) => t.isNotEmpty).join(' · '),
          style: muted,
        ),
        const SizedBox(height: 4),
        Text(c.text,
            style: const TextStyle(fontSize: 14, color: AppColors.ink)),
      ],
    ];
  }
}