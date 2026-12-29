class JobDetail {
  final String technicianComment;
  final List<String> photos;

  const JobDetail({required this.technicianComment, required this.photos});

  factory JobDetail.fromJson(Map<String, dynamic> json) {
    String text(Object? v) => v == null ? '' : '$v'.trim();
    final attachments = json['attachment'];

    return JobDetail(
      technicianComment: text(json['technician_comment']),
      photos: attachments is List
          ? attachments
              .whereType<Map>()
              .map((a) => text(a['attachment']))
              .where((url) => url.isNotEmpty)
              .toList()
          : [],
    );
  }
}