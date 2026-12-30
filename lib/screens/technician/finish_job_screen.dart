import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/fault_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tech_jobs_provider.dart';
import '../../services/job_action_service.dart';
import '../../services/job_detail_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';

typedef _Item = ({String id, String text, bool required});

class FinishJobScreen extends StatefulWidget {
  final String jobId;
  const FinishJobScreen({super.key, required this.jobId});

  @override
  State<FinishJobScreen> createState() => _FinishJobScreenState();
}

class _FinishJobScreenState extends State<FinishJobScreen> {
  final _commentCtrl = TextEditingController();
  final Set<String> _ticked = {};
  final Map<String, XFile> _photos = {};
  final Set<String> _uploaded = {};

  FaultRequest? _job;
  List<_Item> _items = [];
  String? _loadError;
  bool _loading = true;
  bool _sending = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final jobs = context.read<TechJobsProvider>();
    final auth = context.read<AuthProvider>();
    setState(() {
      _loading = true;
      _loadError = null;
    });

    String? error;
    FaultRequest? job;
    var items = <_Item>[];

    await jobs.loadJobs();
    job = jobs.byKey(widget.jobId);
    if (jobs.error != null) {
      error = jobs.error;
    } else if (job == null) {
      error = 'Job not found';
    } else if (job.status != RequestStatus.inProgress) {
      error = 'Only a job in progress can be finished.';
    } else {
      final result = await fetchJobDetail(auth, job);
      final typeId = result.detail?.faultTypeId ?? '';
      if (result.detail == null) {
        error = result.error ?? 'Job not found';
      } else if (typeId.isEmpty) {
        error = 'The checklist cannot be loaded for this job.';
      } else {
        try {
          items = await _fetchChecklist(auth, typeId);
        } catch (_) {
          error = 'Could not load the checklist.';
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _job = job;
      _items = items;
      _loadError = error;
      _loading = false;
    });
  }

  Future<List<_Item>> _fetchChecklist(AuthProvider auth, String typeId) async {
    final res = await http
        .get(
          Uri.parse('https://system.server.wiespl.com/api/check-list/'
              '${Uri.encodeComponent(typeId)}'),
          headers: auth.authHeaders,
        )
        .timeout(const Duration(seconds: 30));
    if (res.statusCode == 401) {
      await auth.clearSession();
      throw Exception('signed out');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.body.contains('No data available')) return [];
    if (res.statusCode != 200 || data['status'] != 200) {
      throw Exception('checklist');
    }
    return (data['check_list'] as List).map((e) {
      return (
        id: '${e['id']}',
        text: '${e['checklist_description'] ?? ''}'.trim(),
        required: '${e['is_required']}' == '1',
      );
    }).toList();
  }

  void _show(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickPhoto(String itemId) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(sheet, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(sheet, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    try {
      final photo = await ImagePicker()
          .pickImage(source: source, maxWidth: 1600, imageQuality: 80);
      if (photo == null || !mounted) return;
      setState(() {
        _photos[itemId] = photo;
        _uploaded.remove(itemId);
      });
    } catch (_) {
      if (mounted) _show('Could not open the camera or gallery.');
    }
  }

  Future<void> _finish() async {
    if (_sending) return;
    final job = _job;
    if (job == null) return;
    final comment = _commentCtrl.text.trim();

    if (_items.isNotEmpty) {
      if (_items.any((i) => i.required && !_ticked.contains(i.id))) {
        return _show('Please tick all items marked with *.');
      }
      if (_ticked.isEmpty) return _show('Please tick at least one item.');
      if (comment.isEmpty) return _show('Please write a comment.');
    }

    setState(() => _sending = true); // blocks a second tap at once
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();

    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Finish this job?'),
        content: const Text('You cannot change it later.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Finish'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (yes != true) {
      setState(() => _sending = false);
      return;
    }

    if (_items.isEmpty) {
      final error = await postJobAction(
        auth,
        'service/progress-status/${job.id}/update',
        {'progress_status': 3},
      );
      return _done(error);
    }

    // Step 1: photos one by one. Stop at the first failure.
    for (final item in _items) {
      final photo = _photos[item.id];
      if (photo == null ||
          !_ticked.contains(item.id) ||
          _uploaded.contains(item.id)) {
        continue;
      }
      String? error;
      try {
        error = await uploadJobPhoto(
          auth,
          jobId: job.id,
          itemId: item.id,
          bytes: await photo.readAsBytes(),
        );
      } catch (_) {
        error = 'Could not read the photo. Please take it again.';
      }
      if (!mounted) return;
      if (error != null) {
        setState(() {
          _sending = false;
          _failed = true;
        });
        return _show('Photo not sent. The job is not finished. $error');
      }
      _uploaded.add(item.id);
    }

    // Step 2: finish the job.
    final error = await postJobAction(auth, 'fault/${job.id}/update', {
      'progress_status': 3,
      'check_list': _items
          .where((i) => _ticked.contains(i.id))
          .map((i) => i.id)
          .join(','),
      'technician_comment': comment,
    });
    await _done(error);
  }

  Future<void> _done(String? error) async {
    if (!mounted) return;
    final jobs = context.read<TechJobsProvider>();

    if (error == null) {
      _show('Job finished.');
      context.pop(); // the job page loads again
      return;
    }

    _show(error);
    await jobs.loadJobs();
    if (!mounted) return;
    // The server may have saved it: leave if the job moved on.
    if (jobs.error == null &&
        jobs.byKey(widget.jobId)?.status != RequestStatus.inProgress) {
      context.pop();
      return;
    }
    setState(() {
      _sending = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    : context.go('/tech/jobs'),
          ),
          title: const Text(
            'Finish job',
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
            children: _content(),
          ),
        ),
      ),
    );
  }

  List<Widget> _content() {
    if (_loading) {
      return const [
        SizedBox(height: 120),
        Center(child: CircularProgressIndicator()),
      ];
    }
    if (_loadError != null) {
      return [
        const SizedBox(height: 120),
        Text(_loadError!, textAlign: TextAlign.center),
        TextButton(onPressed: _load, child: const Text('Retry')),
      ];
    }

    return [
      if (_items.isEmpty)
        const Text('This job has no checklist.')
      else ...[
        const Text('Checklist',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        for (final item in _items) _itemRow(item),
        const SizedBox(height: 16),
        TextField(
          controller: _commentCtrl,
          enabled: !_sending,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Comment',
            hintText: 'What did you do?',
          ),
        ),
      ],
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: _sending ? null : _finish,
        child: _sending
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(_failed ? 'Retry' : 'Finish job'),
      ),
    ];
  }

  Widget _itemRow(_Item item) {
    final ticked = _ticked.contains(item.id);

    return Row(
      children: [
        Checkbox(
          value: ticked,
          onChanged: _sending
              ? null
              : (v) => setState(() {
                    if (v == true) {
                      _ticked.add(item.id);
                    } else {
                      _ticked.remove(item.id);
                    }
                  }),
        ),
        Expanded(child: Text('${item.text}${item.required ? ' *' : ''}')),
        if (ticked)
          TextButton(
            onPressed: _sending ? null : () => _pickPhoto(item.id),
            child: Text(
                _photos.containsKey(item.id) ? 'Photo ✓' : '+ Photo'),
          ),
      ],
    );
  }
}