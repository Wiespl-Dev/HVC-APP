class SystemUserModel {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final String designation;
  final bool? isActive;

  const SystemUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.designation,
    this.isActive,
  });

  factory SystemUserModel.fromJson(Map<String, dynamic> json) {
    return SystemUserModel(
      id: _text(json['id']),
      name: _text(json['full_name']),
      email: _text(json['email']),
      mobile: _text(json['mobile']),
      designation: _text(json['designation']),
      isActive: switch (_text(json['status'])) {
        '1' => true,
        '0' => false,
        _ => null,
      },
    );
  }

  static String _text(Object? value) => value == null ? '' : '$value'.trim();
}