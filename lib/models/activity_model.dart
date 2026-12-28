class ActivityModel {
  final String title;
  final String systemName;
  final int? status;
  final DateTime? createdAt;

  const ActivityModel({
    required this.title,
    required this.systemName,
    this.status,
    this.createdAt,
  });

  // request_description is not read: it can have private details.
  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      title: switch (json['request_type']) {
        'system_temperature' => 'Change temperature',
        'system_humidity' => 'Change humidity',
        'rename_system' => 'Rename system',
        'system_mpin' => 'Change MPIN',
        'system_user_password' => 'Change user password',
        'system_user_edit' => 'Edit user',
        'system_user_status' => 'Change user status',
        'system_user_delete' => 'Delete user',
        _ => 'Request',
      },
      systemName: '${json['system_name'] ?? ''}'.trim(),
      status: int.tryParse('${json['status']}'),
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }

  String get dateText {
    final d = createdAt;
    if (d == null) return '';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final half = d.hour < 12 ? 'AM' : 'PM';
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute $half';
  }
}