import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';

import 'screens/splash_screen.dart';
import 'screens/sign_in_screen.dart';

// Hospital
import 'screens/hospital/systems_screen.dart';
import 'screens/hospital/system_detail_screen.dart';
import 'screens/hospital/control_panel_screen.dart';
import 'screens/hospital/requests_screen.dart';
import 'screens/hospital/request_detail_screen.dart';
import 'screens/hospital/report_problem_screen.dart';
import 'screens/hospital/amc_screen.dart';
import 'screens/hospital/alerts_screen.dart';
import 'screens/hospital/account_screen.dart';
import 'screens/hospital/system_users_screen.dart';
import 'screens/hospital/user_activity_screen.dart';
import 'screens/hospital/change_request_screen.dart';

// Technician
import 'screens/technician/jobs_screen.dart';
import 'screens/technician/job_screen.dart';
import 'screens/technician/finish_job_screen.dart';
import 'screens/technician/history_screen.dart';
import 'screens/technician/tech_account_screen.dart';
import 'screens/technician/tech_amc_screen.dart';
import 'screens/technician/tech_amc_detail_screen.dart';

// Management
import 'screens/management/dashboard_screen.dart';
import 'screens/management/mgmt_requests_screen.dart';
import 'screens/management/mgmt_request_detail_screen.dart';
import 'screens/management/team_screen.dart';
import 'screens/management/mgmt_technician_detail_screen.dart';
import 'screens/management/mgmt_amc_screen.dart';
import 'screens/management/more_screen.dart';
import 'screens/management/mgmt_account_screen.dart';
import 'screens/management/create_non_plc_screen.dart';

class _Placeholder extends StatelessWidget {
  final String title;

  const _Placeholder(this.title);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text('$title — to be built'),
      ),
    );
  }
}

class HospitalShell extends StatelessWidget {
  final Widget child;
  final int index;

  const HospitalShell({
    super.key,
    required this.child,
    required this.index,
  });

  static const _tabs = [
    ('/hospital/systems', 'Systems', Icons.grid_view_rounded),
    ('/hospital/requests', 'Requests', Icons.assignment_outlined),
    ('/hospital/amc', 'AMC', Icons.verified_outlined),
    ('/hospital/alerts', 'Alerts', Icons.notifications_none_rounded),
    ('/hospital/account', 'Account', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return _shell(context, child, index, _tabs);
  }
}

class TechShell extends StatelessWidget {
  final Widget child;
  final int index;

  const TechShell({
    super.key,
    required this.child,
    required this.index,
  });

  static const _tabs = [
    ('/tech/jobs', 'Jobs', Icons.work_outline),
    ('/tech/history', 'History', Icons.history),
    ('/tech/alerts', 'Alerts', Icons.notifications_none_rounded),
    ('/tech/account', 'Account', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return _shell(context, child, index, _tabs);
  }
}

class MgmtShell extends StatelessWidget {
  final Widget child;
  final int index;

  const MgmtShell({
    super.key,
    required this.child,
    required this.index,
  });

  static const _tabs = [
    ('/mgmt/dashboard', 'Dashboard', Icons.dashboard_outlined),
    ('/mgmt/requests', 'Requests', Icons.assignment_outlined),
    ('/mgmt/team', 'Team', Icons.group_outlined),
    ('/mgmt/amc', 'AMC', Icons.verified_outlined),
    ('/mgmt/more', 'More', Icons.more_horiz_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return _shell(context, child, index, _tabs);
  }
}

Widget _shell(
  BuildContext context,
  Widget child,
  int index,
  List<(String, String, IconData)> tabs,
) {
  return Scaffold(
    body: child,
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.navy900.withValues(alpha: 0.08),
      onDestinationSelected: (i) {
        context.go(tabs[i].$1);
      },
      destinations: tabs
          .map(
            (tab) => NavigationDestination(
              icon: Icon(tab.$3),
              label: tab.$2,
            ),
          )
          .toList(),
    ),
  );
}

GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: auth,
    redirect: (_, state) {
      final path = state.uri.path;

      if (path == '/' || path == '/forgot-password') {
        return null;
      }

      if (!auth.isSignedIn) {
        return path == '/sign-in' ? null : '/sign-in';
      }

      final home = switch (auth.role) {
        'tech' => '/tech/jobs',
        'mgmt' => '/mgmt/dashboard',
        _ => '/hospital/systems',
      };

      // Each role can open only its own pages.
      return path.startsWith('/${auth.role}/') ? null : home;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (_, _) => const SignInScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, _) => const _Placeholder('Forgot password'),
      ),

      // HOSPITAL ROUTES
      GoRoute(
        path: '/hospital/change-request',
        builder: (_, _) => const ChangeRequestScreen(),
      ),
      GoRoute(
        path: '/hospital/systems',
        builder: (_, _) => const HospitalShell(
          index: 0,
          child: SystemsScreen(),
        ),
      ),
      GoRoute(
        path: '/hospital/requests',
        builder: (_, _) => const HospitalShell(
          index: 1,
          child: RequestsScreen(),
        ),
      ),
      GoRoute(
        path: '/hospital/amc',
        builder: (_, _) => const HospitalShell(
          index: 2,
          child: AmcScreen(),
        ),
      ),
      GoRoute(
        path: '/hospital/alerts',
        builder: (_, _) => const HospitalShell(
          index: 3,
          child: AlertsScreen(),
        ),
      ),
      GoRoute(
        path: '/hospital/account',
        builder: (_, _) => const HospitalShell(
          index: 4,
          child: AccountScreen(),
        ),
      ),
      GoRoute(
        path: '/hospital/users',
        redirect: (_, _) =>
            auth.user?['type'] == 'User' ? null : '/hospital/account',
        builder: (_, _) => const SystemUsersScreen(),
      ),
      GoRoute(
        path: '/hospital/users/:id/activity',
        redirect: (_, _) =>
            auth.user?['type'] == 'User' ? null : '/hospital/account',
        builder: (_, state) {
          final name = state.extra as String?;

          return UserActivityScreen(
            userId: state.pathParameters['id']!,
            title: name == null ? 'Activity' : 'Activity: $name',
          );
        },
      ),
      GoRoute(
        path: '/hospital/activity',
        builder: (_, _) => UserActivityScreen(
          userId: '${auth.user?['id']}',
          title: 'My activity',
        ),
      ),
      GoRoute(
        path: '/hospital/system/:id',
        builder: (_, state) => SystemDetailScreen(
          systemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/hospital/system/:id/control',
        builder: (_, state) => ControlPanelScreen(
          systemId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/hospital/report/:id',
        builder: (_, state) => ReportProblemScreen(
          systemId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/hospital/report',
        builder: (_, _) => const ReportProblemScreen(),
      ),
      GoRoute(
        path: '/hospital/request/:id',
        builder: (_, state) => RequestDetailScreen(
          requestId: state.pathParameters['id']!,
        ),
      ),

      // TECHNICIAN ROUTES
      GoRoute(
        path: '/tech/jobs',
        builder: (_, _) => const TechShell(
          index: 0,
          child: JobsScreen(),
        ),
      ),
      GoRoute(
        path: '/tech/history',
        builder: (_, _) => const TechShell(
          index: 1,
          child: HistoryScreen(),
        ),
      ),
      GoRoute(
        path: '/tech/alerts',
        builder: (_, _) => const TechShell(
          index: 2,
          child: AlertsScreen(),
        ),
      ),
      GoRoute(
        path: '/tech/account',
        builder: (_, _) => const TechShell(
          index: 3,
          child: TechAccountScreen(),
        ),
      ),
      GoRoute(
        path: '/tech/job/:id/finish',
        builder: (_, state) => FinishJobScreen(
          jobId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/tech/job/:id',
        builder: (_, state) => JobScreen(
          jobId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/tech/amc',
        builder: (_, _) => const TechAmcScreen(),
      ),
      GoRoute(
        path: '/tech/amc/:id',
        builder: (_, state) => TechAmcDetailScreen(
          serviceId: state.pathParameters['id']!,
        ),
      ),

      // MANAGEMENT ROUTES
      GoRoute(
        path: '/mgmt/dashboard',
        builder: (_, _) => const MgmtShell(
          index: 0,
          child: DashboardScreen(),
        ),
      ),
      GoRoute(
        path: '/mgmt/requests',
        builder: (_, _) => const MgmtShell(
          index: 1,
          child: MgmtRequestsScreen(),
        ),
      ),
      GoRoute(
        path: '/mgmt/team',
        builder: (_, _) => const MgmtShell(
          index: 2,
          child: TeamScreen(),
        ),
      ),

      // Task 25: Technician details
      GoRoute(
        path: '/mgmt/team/:id',
        builder: (_, state) => MgmtTechnicianDetailScreen(
          technicianId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/mgmt/amc',
        builder: (_, _) => const MgmtShell(
          index: 3,
          child: MgmtAmcScreen(),
        ),
      ),
      GoRoute(
        path: '/mgmt/more',
        builder: (_, _) => const MgmtShell(
          index: 4,
          child: MoreScreen(),
        ),
      ),
      GoRoute(
        path: '/mgmt/alerts',
        builder: (_, _) => const AlertsScreen(),
      ),
      GoRoute(
        path: '/mgmt/account',
        builder: (_, _) => const MgmtAccountScreen(),
      ),
      GoRoute(
        path: '/mgmt/request/:id',
        builder: (_, state) => MgmtRequestDetailScreen(
          requestId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/mgmt/create-non-plc',
        builder: (_, _) => const CreateNonPlcScreen(),
      ),
    ],
  );
}