import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

/// Read-only checklist of one job. Hidden when there are no items.
class JobChecklist extends StatefulWidget {
  final String faultTypeId;
  final Set<String> doneIds;
  const JobChecklist(
      {super.key, required this.faultTypeId, required this.doneIds});

  @override
  State<JobChecklist> createState() => _JobChecklistState();
}

class _JobChecklistState extends State<JobChecklist> {
  List<({String id, String text})> _items = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.faultTypeId.isEmpty) return;
    final auth = context.read<AuthProvider>();
    if (_error != null) setState(() => _error = null);

    try {
      final res = await http
          .get(
            Uri.parse('https://system.server.wiespl.com/api/check-list/'
                '${Uri.encodeComponent(widget.faultTypeId)}'),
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
      if (!mounted) return;
      if (res.body.contains('No data available')) return;
      if (res.statusCode != 200 || data['status'] != 200) {
        setState(() => _error = 'Could not load the checklist.');
        return;
      }
      final items = (data['check_list'] as List)
          .whereType<Map>()
          .map((e) => (
                id: '${e['id']}',
                text: '${e['checklist_description'] ?? ''}'.trim(),
              ))
          .where((e) => e.text.isNotEmpty)
          .toList();
      setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load the checklist.');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          children: [
            Text(_error!, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_items.isEmpty) return const SizedBox.shrink();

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
            'Checklist',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          for (final item in _items) _row(item.id, item.text),
        ],
      ),
    );
  }

  Widget _row(String id, String text) {
    final done = widget.doneIds.contains(id);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 20,
            color: done ? const Color(0xFF166534) : AppColors.muted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 14, color: AppColors.ink)),
          ),
        ],
      ),
    );
  }
}