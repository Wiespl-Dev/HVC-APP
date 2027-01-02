import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../models/fault_request_model.dart';
import '../../providers/mgmt_service_requests_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_chip.dart';
import 'mgmt_general_tab.dart';

class MgmtRequestsScreen extends StatefulWidget {
  const MgmtRequestsScreen({super.key});

  @override
  State<MgmtRequestsScreen> createState() => _MgmtRequestsScreenState();
}

class _MgmtRequestsScreenState extends State<MgmtRequestsScreen> {
  static const _filters = ['All', 'Open', 'Active', 'Solved', 'Rejected'];

  int _tab = 0; // 0 Service, 1 General
  bool _generalOpened = false; // load General only when opened
  FaultSource _source = FaultSource.plc;
  String _filter = 'All';
  String _search = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() =>
      context.read<MgmtServiceRequestsProvider>().load(_source);

  bool _matches(FaultRequest r) {
    final statusOk = switch (_filter) {
      'Open' => r.status == RequestStatus.open,
      'Active' => r.status == RequestStatus.assigned ||
          r.status == RequestStatus.accepted ||
          r.status == RequestStatus.inProgress ||
          r.status == RequestStatus.onHold,
      'Solved' => r.status == RequestStatus.solved,
      'Rejected' => r.status == RequestStatus.rejected,
      _ => true,
    };
    final text = _search.trim().toLowerCase();
    return statusOk &&
        (text.isEmpty ||
            r.siteName.toLowerCase().contains(text) ||
            r.systemName.toLowerCase().contains(text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Requests',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('Service')),
                  ButtonSegment(value: 1, label: Text('General')),
                ],
                selected: {_tab},
                onSelectionChanged: (value) => setState(() {
                  _tab = value.first;
                  if (_tab == 1) _generalOpened = true;
                }),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  _serviceTab(),
                  _generalOpened
                      ? const MgmtGeneralTab()
                      : const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceTab() {
    final provider = context.watch<MgmtServiceRequestsProvider>();
    final all = provider.list(_source);
    final error = provider.error(_source);
    final list = (all ?? []).where(_matches).toList();

    return Column(
      children: [
        _chips([
          for (final source in FaultSource.values)
            ChoiceChip(
              label: Text(source.label),
              selected: _source == source,
              onSelected: (_) {
                setState(() => _source = source);
                if (provider.list(source) == null) provider.load(source);
              },
            ),
        ]),
        _chips([
          for (final filter in _filters)
            ChoiceChip(
              label: Text(filter),
              selected: _filter == filter,
              onSelected: (_) => setState(() => _filter = filter),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Search hospital or system',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: _body(all, list, error),
          ),
        ),
      ],
    );
  }

  Widget _chips(List<Widget> chips) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            for (final chip in chips) ...[chip, const SizedBox(width: 8)],
          ],
        ),
      );

  Widget _message(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
        children: children,
      );

  Widget _body(
    List<FaultRequest>? all,
    List<FaultRequest> list,
    String? error,
  ) {
    if (error != null) {
      return _message([
        Text(error, textAlign: TextAlign.center),
        TextButton(onPressed: _load, child: const Text('Retry')),
      ]);
    }
    if (all == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (list.isEmpty) {
      return _message(const [
        Text('No requests found', textAlign: TextAlign.center),
      ]);
    }
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (_, i) => _card(list[i]),
    );
  }

  Widget _card(FaultRequest r) {
    String text(String value) => value.isEmpty ? 'Not available' : value;

    return GestureDetector(
      onTap: () => context.push('/mgmt/request/${r.key}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    text(r.title),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                StatusChip.fromStatus(r.status),
              ],
            ),
            const SizedBox(height: 6),
            Text('${text(r.siteName)} · ${text(r.systemName)}',
                style: const TextStyle(fontSize: 14, color: AppColors.ink)),
            const SizedBox(height: 4),
            Text(
              [
                r.technicianName.isEmpty ? 'Not assigned' : r.technicianName,
                r.dateText,
              ].where((t) => t.isNotEmpty).join(' · '),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}