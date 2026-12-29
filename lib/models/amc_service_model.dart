class AmcServiceModel {
  final String id;
  final String siteName;
  final String systemName;
  final int? status; // different numbers from the job status
  final DateTime? date;

  const AmcServiceModel({
    required this.id,
    required this.siteName,
    required this.systemName,
    this.status,
    this.date,
  });

  factory AmcServiceModel.fromJson(Map<String, dynamic> json) {
    String text(Object? v) => v == null ? '' : '$v'.trim();

    return AmcServiceModel(
      id: text(json['id']),
      siteName: text(json['site_name']),
      systemName: text(json['system_name']),
      status: int.tryParse(text(json['status'])),
      date: DateTime.tryParse(text(json['service_date'])),
    );
  }

  bool get isOpen => const [0, 1, 4, 5].contains(status);
  bool get isCompleted => status == 2;

  String get dateText {
    final d = date;
    if (d == null) return 'Not available';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${months[d.month - 1]} ${d.year}';
  }
}