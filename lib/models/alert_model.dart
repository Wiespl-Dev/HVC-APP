class AlertModel {
  final String title;
  final String description;
  final bool isUnread;
  final DateTime? createdAt;

  const AlertModel({
    required this.title,
    required this.description,
    required this.isUnread,
    this.createdAt,
  });

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      title: '${json['title'] ?? ''}',
      description: '${json['description'] ?? ''}',
      isUnread: '${json['read_status']}' == '0',
      createdAt: DateTime.tryParse('${json['created_at'] ?? ''}')?.toLocal(),
    );
  }

  /// Like "26 Dec 2026, 11:20 AM".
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