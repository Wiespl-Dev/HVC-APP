import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../models/general_request_model.dart';
import '../../widgets/status_chip.dart';

class GeneralRequestDetailScreen extends StatelessWidget {
  final String requestId;
  const GeneralRequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context) {
    final r = demoGeneralRequests.firstWhere(
      (g) => g.id == requestId,
      orElse: () => demoGeneralRequests.first,
    );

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
          r.id,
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
                      StatusChip.fromStatus(r.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${r.type} request',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    r.systemName,
                    style: const TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    r.description,
                    style: const TextStyle(fontSize: 15, color: AppColors.ink),
                  ),
                  if (r.decidedBy != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Decided by ${r.decidedBy}',
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.muted),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}