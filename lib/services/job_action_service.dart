import 'dart:convert';

import 'package:http/http.dart' as http;

import '../providers/auth_provider.dart';

/// Sends one job action. Returns null on success, or a message to show.
/// It never tries again by itself.
Future<String?> postJobAction(
  AuthProvider auth,
  String path,
  Map<String, Object> body,
) async {
  const unsure = 'We are not sure it was saved.';

  try {
    final res = await http
        .post(
          Uri.parse('https://system.server.wiespl.com/api/$path'),
          headers: auth.authHeaders,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));

    if (res.statusCode == 401) {
      await auth.clearSession();
      return 'Please sign in again.';
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data['status'] == 401) {
      await auth.clearSession();
      return 'Please sign in again.';
    }
    if (res.statusCode == 422) {
      final errors = data['errors'] as Map<String, dynamic>;
      final first = errors.values.first;
      return '${first is List ? first.first : first}';
    }
    if (res.statusCode == 500 || data['status'] == 500) return unsure;
    if (data['status'] == 200) return null;
    return data['msg']?.toString() ?? unsure;
  } catch (_) {
    // Timeout, connection problem or unreadable reply.
    return unsure;
  }
}