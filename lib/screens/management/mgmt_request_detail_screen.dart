import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/request_model.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/status_chip.dart';

class MgmtRequestDetailScreen extends StatefulWidget {
  final String requestId;
  const MgmtRequestDetailScreen({super.key, required this.requestId});

  @override
  State<MgmtRequestDetailScreen> createState() =>
      _MgmtRequestDetailScreenState();
}

class _MgmtRequestDetailScreenState extends State<MgmtRequestDetailScreen> {
  late ServiceRequest _request;
  String? _selectedTech;
  String? _selectedHelper;

  static const _technicians = [
    'Ravi Kumar',
    'Suresh',
    'Anita Desai',
    'Manish Patel',
  ];

  static const _helpers = [
    'Ramesh',
    'Kiran',
    'Vijay',
    'Deepak',
  ];

  @override
  void initState() {
    super.initState();
    _request = demoRequests.firstWhere(
      (r) => r.id == widget.requestId,
      orElse: () => demoRequests.first,
    );
    _selectedTech = _request.technicianName;
  }

  void _assign() {
    if (_selectedTech == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a technician first.')),
      );
      return;
    }
    context
        .read<RequestsProvider>()
        .assignTechnician(_request.id, _selectedTech!);
    setState(() {
      _request = _request.copyWith(
        status: RequestStatus.assigned,
        technicianName: _selectedTech,
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Assigned to $_selectedTech.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chip = StatusChip.fromStatus(_request.status);
    final canAssign = _request.status == RequestStatus.open ||
        _request.status == RequestStatus.rejected;

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          _request.id,
          style: const TextStyle(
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
            Container(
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
                      const Text('Status',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.muted)),
                      const Spacer(),
                      chip,
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _request.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_request.systemName} · ${_request.isPlc ? 'PLC' : 'Non-PLC'}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.muted),
                  ),
                  if (_request.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      _request.description,
                      style: const TextStyle(
                          fontSize: 15, color: AppColors.ink),
                    ),
                  ],
                  if (_request.technicianName != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.person_outline,
                            size: 18, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Text(
                          'Assigned to ${_request.technicianName}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (canAssign) ...[
              Container(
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
                      'Assign technician',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedTech,
                      decoration: const InputDecoration(
                        labelText: 'Technician',
                      ),
                      items: _technicians
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(t),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedTech = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedHelper,
                      decoration: const InputDecoration(
                        labelText: 'Helper (optional)',
                      ),
                      items: _helpers
                          .map((h) => DropdownMenuItem(
                                value: h,
                                child: Text(h),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedHelper = v),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _assign,
                      child: const Text('Assign'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}