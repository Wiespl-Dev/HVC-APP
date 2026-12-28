class AmcModel {
  final String systemId;
  final String systemName;
  final DateTime? startDate;
  final DateTime? endDate;

  const AmcModel({
    required this.systemId,
    required this.systemName,
    this.startDate,
    this.endDate,
  });

  factory AmcModel.fromJson(Map<String, dynamic> json) {
    final system = json['system'];
    final name = system is Map ? '${system['name'] ?? ''}'.trim() : '';

    return AmcModel(
      systemId: '${json['system_id'] ?? ''}',
      systemName: name.isEmpty ? 'System not available' : name,
      startDate: _date(json['start_date']),
      endDate: _date(json['end_date']),
    );
  }

  /// Reads 10/01/2026, 10-01-2026 (day first) and 2026-01-10.
  static DateTime? _date(Object? value) {
    final text = '${value ?? ''}'.trim();
    int year, month, day;

    final dayFirst =
        RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$').firstMatch(text);
    final yearFirst =
        RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(text);

    if (dayFirst != null) {
      day = int.parse(dayFirst.group(1)!);
      month = int.parse(dayFirst.group(2)!);
      year = int.parse(dayFirst.group(3)!);
    } else if (yearFirst != null) {
      year = int.parse(yearFirst.group(1)!);
      month = int.parse(yearFirst.group(2)!);
      day = int.parse(yearFirst.group(3)!);
    } else {
      return null;
    }

    final date = DateTime(year, month, day);
    // Reject impossible dates such as 31/02/2026.
    return date.month == month && date.day == day ? date : null;
  }

  /// Days from today to the end date. Negative means it has ended.
  int? get _difference {
    final end = endDate;
    if (end == null) return null;
    final now = DateTime.now();
    return DateTime.utc(end.year, end.month, end.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
  }

  /// null when the end date is missing or not readable.
  bool? get isActive {
    final days = _difference;
    return days == null ? null : days >= 0;
  }

  String get daysLeftText {
    final days = _difference;
    if (days == null) return 'Not available';
    if (days < 0) return '0 days';
    return days == 1 ? '1 day' : '$days days';
  }

  String get startText => _format(startDate);
  String get endText => _format(endDate);

  static String _format(DateTime? d) {
    if (d == null) return 'Not available';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${months[d.month - 1]} ${d.year}';
  }
}