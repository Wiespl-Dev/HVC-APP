import 'dart:convert';

import 'package:controller_android/providers/auth_provider.dart';
import 'package:controller_android/providers/mgmt_team_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // In tests every server call fails, so the jobs cannot load.
  test('Retry shows loading, not an empty list', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
      (call) async => call.method != 'read'
          ? null
          : (call.arguments as Map)['key'] == 'token'
              ? 'test'
              : jsonEncode({'id': 1, 'type': 'Management'}),
    );
    final auth = AuthProvider();
    await auth.load();
    final team = MgmtTeamProvider(auth);

    await team.loadJobs('7');
    expect(team.jobsError, isNotNull);
    expect(team.jobsLoaded, isTrue);

    final retry = team.loadJobs('7');
    expect(team.jobsLoaded, isFalse);
    await retry;
    expect(team.jobsError, isNotNull);
  });
}
