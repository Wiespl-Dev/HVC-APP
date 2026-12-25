class SystemModel {
  final String id;
  final String name;
  final bool isPlc;
  final bool isOn;
  final double? temp;
  final double? rh;

  const SystemModel({
    required this.id,
    required this.name,
    required this.isPlc,
    required this.isOn,
    this.temp,
    this.rh,
  });

  /// [userIsPlc] is given for type User, where the value comes from the login.
  factory SystemModel.fromJson(Map<String, dynamic> json, {Object? userIsPlc}) {
    return SystemModel(
      id: json['id'].toString(),
      name: '${json['name'] ?? ''}',
      isPlc: '${userIsPlc ?? json['is_plc']}' == '1',
      isOn: json['system_status'] == 'ON',
      temp: _tenth(json['active_temperature']),
      rh: _tenth(json['relative_hummidity']),
    );
  }

  static double? _tenth(Object? value) {
    final number = double.tryParse('${value ?? ''}'.trim());
    return number == null ? null : number / 10;
  }

  String get temperatureText => !isOn || temp == null
      ? 'Not available'
      : '${temp!.toStringAsFixed(1)} °C';

  String get humidityText => !isOn || rh == null
      ? 'Not available'
      : '${rh!.toStringAsFixed(rh! % 1 == 0 ? 0 : 1)} %';
}