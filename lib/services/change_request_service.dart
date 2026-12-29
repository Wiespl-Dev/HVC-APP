import 'dart:convert';

import 'package:http/http.dart' as http;

import '../providers/auth_provider.dart';

class ChangeRequestResult {
  final bool sent;
  final String message;
  const ChangeRequestResult(this.sent, this.message);
}

/// Sends one request. It never tries again by itself.
Future<ChangeRequestResult> sendChangeRequest({
  required AuthProvider auth,
  required String systemId,
  required String requestType,
  required String description,
}) async {
  const unsure = ChangeRequestResult(
    false,
    'We are not sure it was sent. '
    'Check My activity before you send again.',
  );
  const signIn = ChangeRequestResult(false, 'Please sign in again.');

  final user = auth.user;
  if (user == null) return signIn;
  final site = '${user['site_id'] ?? ''}'.trim();
  if (site.isEmpty || site == 'null') {
    return const ChangeRequestResult(
        false, 'No hospital site is linked to this account.');
  }

  try {
    final res = await http
        .post(
          Uri.parse(
              'https://system.server.wiespl.com/api/general-request/store'),
          headers: auth.authHeaders,
          body: jsonEncode({
            'site_id': user['site_id'],
            'system_id': int.tryParse(systemId) ?? systemId,
            'user_id': user['id'],
            'request_type': requestType,
            'request_description': description,
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (res.statusCode == 401) {
      await auth.clearSession();
      return signIn;
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data['status'] == 401) {
      await auth.clearSession();
      return signIn;
    }
    if (res.statusCode == 422) {
      final errors = data['errors'] as Map<String, dynamic>;
      final first = errors.values.first;
      return ChangeRequestResult(
          false, '${first is List ? first.first : first}');
    }
    if (res.statusCode == 200 && data['status'] == 200) {
      final msg = '${data['msg'] ?? ''}';
      // "Wait!" means an old request is still pending: nothing was sent.
      if (msg.startsWith('Wait!')) return ChangeRequestResult(false, msg);
      return const ChangeRequestResult(true, 'Change request sent to WIESPL.');
    }
    return unsure;
  } catch (_) {
    // Timeout, connection problem or unreadable reply.
    return unsure;
  }
}