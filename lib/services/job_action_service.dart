import 'dart:convert';

import 'package:http/http.dart' as http;

import '../providers/auth_provider.dart';

const _baseUrl = 'https://system.server.wiespl.com/api';
const _unsure = 'We are not sure it was saved.';

/// Returns null on success, or a message to show.
Future<String?> _read(AuthProvider auth, http.Response res) async {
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
  if (res.statusCode == 500 || data['status'] == 500) return _unsure;
  if (data['status'] == 200) return null;
  return data['msg']?.toString() ?? _unsure;
}

/// Sends one job action. It never tries again by itself.
Future<String?> postJobAction(
  AuthProvider auth,
  String path,
  Map<String, Object> body,
) async {
  try {
    final res = await http
        .post(
          Uri.parse('$_baseUrl/$path'),
          headers: auth.authHeaders,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    return await _read(auth, res);
  } catch (_) {
    return _unsure;
  }
}

/// Uploads the photo of one checklist item.
Future<String?> uploadJobPhoto(
  AuthProvider auth, {
  required String jobId,
  required String itemId,
  required List<int> bytes,
}) async {
  // Never call without a photo: it deletes the old one.
  if (bytes.isEmpty) return 'The photo is empty. Please take it again.';

  try {
    final request = http.MultipartRequest(
        'POST', Uri.parse('$_baseUrl/fault/upload-fault-attachment'))
      // No JSON Content-Type for this request.
      ..headers.addAll({
        'Accept': 'application/json',
        'Authorization': auth.authHeaders['Authorization'] ?? '',
      })
      ..fields.addAll({
        'fault_id': jobId,
        'check_list_id': itemId,
        'technician_id': '${auth.user?['id']}',
      })
      ..files.add(http.MultipartFile.fromBytes('attachment', bytes,
          filename: 'photo.jpg'));

    final res = await http.Response.fromStream(
            await request.send().timeout(const Duration(seconds: 60)))
        .timeout(const Duration(seconds: 60));
    return await _read(auth, res);
  } catch (_) {
    return 'The photo was not confirmed. Please try again.';
  }
}