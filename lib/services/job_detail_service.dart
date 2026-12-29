import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/fault_request_model.dart';
import '../models/job_detail_model.dart';
import '../providers/auth_provider.dart';

class JobDetailResult {
  final JobDetail? detail;
  final bool notFound;
  final String? error;
  const JobDetailResult({this.detail, this.notFound = false, this.error});
}

/// Reads one job. Only call it for a job from the technician's own lists.
Future<JobDetailResult> fetchJobDetail(
    AuthProvider auth, FaultRequest job) async {
  try {
    final res = await http
        .get(
          Uri.parse(
              'https://system.server.wiespl.com/api/fault-details/${job.id}'),
          headers: auth.authHeaders,
        )
        .timeout(const Duration(seconds: 30));

    if (res.statusCode == 404) return const JobDetailResult(notFound: true);
    if (res.statusCode == 401) {
      await auth.clearSession();
      return const JobDetailResult(error: 'Please sign in again.');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data['status'] == 401) {
      await auth.clearSession();
      return const JobDetailResult(error: 'Please sign in again.');
    }
    if (data['status'] == 404) return const JobDetailResult(notFound: true);
    if (res.statusCode != 200 || data['status'] != 200) {
      return JobDetailResult(
          error: data['msg']?.toString() ?? 'Could not load the job.');
    }

    final result = data['result'] as Map<String, dynamic>;
    // Never show a PLC job's photos on a Non-PLC job, or the reverse.
    final isPlc = result['is_plc'];
    if (isPlc != null && ('$isPlc' == '1') != job.isPlc) {
      return const JobDetailResult(notFound: true);
    }
    return JobDetailResult(detail: JobDetail.fromJson(result));
  } on TimeoutException {
    return const JobDetailResult(
        error: 'The server took too long. Please try again.');
  } on http.ClientException {
    return const JobDetailResult(
        error: 'No internet connection. Please try again.');
  } catch (_) {
    return const JobDetailResult(
        error: 'Something went wrong. Please try again.');
  }
}