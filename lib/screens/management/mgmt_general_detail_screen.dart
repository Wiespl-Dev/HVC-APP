import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../models/general_request_model.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/status_chip.dart';

class MgmtGeneralDetailScreen extends StatefulWidget {
  final String requestId;
  const MgmtGeneralDetailScreen({super.key, required this.requestId});

  @override
  State<MgmtGeneralDetailScreen> createState() =>
      _MgmtGeneralDetailScreenState();
}

class _MgmtGeneralDetailScreenState extends State<MgmtGeneralDetailScreen> {
  late GeneralRequest _request;

  @override
  void initState() {
    super.initState();
    _request = demoGeneralRequests.firstWhere(
      (g) => g.id == widget.requestId,
      orElse: () => demoGeneralRequests.first,
    );
  }

  void _decide(RequestStatus status) {
    context.read<RequestsProvider>().decideGeneralRequest(_request.id, status);
    setState(() {
      _request = _request.copyWith(
        status: status,
        decidedBy: 'Service desk',
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request ${status.name}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canDecide = _request.status == RequestStatus.pending;

    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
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
                      StatusChip.fromStatus(_request.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_request.type} request',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _request.systemName,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _request.description,
                    style: const TextStyle(fontSize: 15, color: AppColors.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (canDecide)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _decide(RequestStatus.rejected),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: const Color(0xFF991B1B),
                        side: const BorderSide(color: Color(0xFF991B1B)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Reject'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _decide(RequestStatus.applied),
                      child: const Text('Approve'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}