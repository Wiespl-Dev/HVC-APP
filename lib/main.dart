import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'router.dart';

import 'providers/auth_provider.dart';
import 'providers/systems_provider.dart';
import 'providers/requests_provider.dart';
import 'providers/hospital_requests_provider.dart';
import 'providers/alerts_provider.dart';
import 'providers/amc_provider.dart';
import 'providers/system_users_provider.dart';
import 'providers/user_activity_provider.dart';
import 'providers/tech_jobs_provider.dart';
import 'providers/tech_history_provider.dart';
import 'providers/tech_amc_provider.dart';
import 'providers/mgmt_dashboard_provider.dart';
import 'providers/mgmt_service_requests_provider.dart';
import 'providers/mgmt_general_provider.dart';
import 'providers/mgmt_team_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final auth = AuthProvider();
  await auth.load();

  runApp(
    WiesplApp(
      auth: auth,
      router: createRouter(auth),
    ),
  );
}

class WiesplApp extends StatelessWidget {
  final AuthProvider auth;
  final GoRouter router;

  const WiesplApp({
    super.key,
    required this.auth,
    required this.router,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
          create: (_) => SystemsProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => HospitalRequestsProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => AlertsProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => AmcProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => SystemUsersProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => UserActivityProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => TechJobsProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => TechHistoryProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => TechAmcProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => MgmtDashboardProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => MgmtServiceRequestsProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => MgmtGeneralProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => MgmtTeamProvider(auth),
        ),
        ChangeNotifierProvider(
          create: (_) => RequestsProvider(),
        ),
      ],
      child: MaterialApp.router(
        title: 'WIESPL',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: router,
      ),
    );
  }
}