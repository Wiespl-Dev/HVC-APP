import 'package:material_ui/material_ui.dart';
import '../screens/hospital/systems_screen.dart';

class SystemsProvider extends ChangeNotifier {
  String _filter = 'All'; // All | PLC | Non-PLC

  List<SystemModel> get all => demoSystems;

  String get filter => _filter;

  List<SystemModel> get filtered {
    switch (_filter) {
      case 'PLC':
        return demoSystems.where((s) => s.isPlc).toList();
      case 'Non-PLC':
        return demoSystems.where((s) => !s.isPlc).toList();
      default:
        return demoSystems;
    }
  }

  int get total => demoSystems.length;
  int get runningCount =>
      demoSystems.where((s) => s.running && !s.fault).length;
  int get faultsCount => demoSystems.where((s) => s.fault).length;

  void setFilter(String f) {
    _filter = f;
    notifyListeners();
  }

  SystemModel byId(String id) => demoSystems.firstWhere(
        (s) => s.id == id,
        orElse: () => demoSystems.first,
      );

  // Update set-points (used by Control Panel)
  void updateSetPoints(String id, {double? tempSet, int? rhSet}) {
    final idx = demoSystems.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    final s = demoSystems[idx];
    demoSystems[idx] = SystemModel(
      id: s.id,
      name: s.name,
      isPlc: s.isPlc,
      temp: s.temp,
      tempSet: tempSet ?? s.tempSet,
      rh: s.rh,
      rhSet: rhSet ?? s.rhSet,
      running: s.running,
      fault: s.fault,
    );
    notifyListeners();
  }
}