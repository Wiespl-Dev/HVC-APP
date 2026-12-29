class JobDetail {
  final String technicianComment;
  final List<String> photos;
  final String faultTypeId;
  final Set<String> doneIds; // finished checklist items

  const JobDetail({
    required this.technicianComment,
    required this.photos,
    required this.faultTypeId,
    required this.doneIds,
  });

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
      faultTypeId: text(json['fault_type_id']),
      // Comes as text such as "1,4", or null.
      doneIds: text(json['check_list'])
          .split(',')
          .map((id) => id.trim())
          .where((id) => id.isNotEmpty)
          .toSet(),
    );
  }
}