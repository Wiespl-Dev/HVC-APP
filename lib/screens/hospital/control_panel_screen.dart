import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/systems_provider.dart';
import '../../providers/requests_provider.dart';
import 'systems_screen.dart';

class ControlPanelScreen extends StatefulWidget {
  final String systemId;
  const ControlPanelScreen({super.key, required this.systemId});

  @override
  State<ControlPanelScreen> createState() => _ControlPanelScreenState();
}

class _ControlPanelScreenState extends State<ControlPanelScreen> {
  late SystemModel _system;

  double _setTemp = 21.0;
  int _setRh = 50;
  bool _powerOn = true;
  bool _nightMode = false;
  bool _fumigation = false;

  Timer? _surgeryTimer;
  int _surgerySeconds = 0;

  @override
  void initState() {
    super.initState();
    _system = demoSystems.firstWhere(
      (s) => s.id == widget.systemId,
      orElse: () => demoSystems.first,
    );
    _setTemp = _system.tempSet;
    _setRh = _system.rhSet;
  }

  @override
  void dispose() {
    _surgeryTimer?.cancel();
    super.dispose();
  }

  void _toggleSurgeryTimer() {
    if (_surgeryTimer != null) {
      _surgeryTimer!.cancel();
      setState(() => _surgeryTimer = null);
    } else {
      _surgeryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _surgerySeconds++);
      });
    }
  }

  void _resetSurgeryTimer() {
    _surgeryTimer?.cancel();
    setState(() {
      _surgeryTimer = null;
      _surgerySeconds = 0;
    });
  }

  String _fmtTime(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
        title: Text(
          '${_system.name} · Control panel',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Unlocked · timer',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline,
                      color: Color(0xFFB45309), size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'No pending set-point request',
                      style: TextStyle(
                          fontSize: 13, color: Color(0xFFB45309)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _actualCard(
                    label: 'Actual temp',
                    value: '${_system.temp.toStringAsFixed(1)} °C',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actualCard(
                    label: 'Actual RH',
                    value: '${_system.rh} %',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _stepperCard(
              title: 'Set temperature · allowed range 18.0 – 26.0',
              valueText: '${_setTemp.toStringAsFixed(1)} °C',
              onMinus: () => setState(() {
                if (_setTemp > 18.0) _setTemp -= 0.5;
              }),
              onPlus: () => setState(() {
                if (_setTemp < 26.0) _setTemp += 0.5;
              }),
            ),
            const SizedBox(height: 12),
            _stepperCard(
              title: 'Set humidity · allowed range 30 – 70',
              valueText: '$_setRh %',
              onMinus: () => setState(() {
                if (_setRh > 30) _setRh -= 1;
              }),
              onPlus: () => setState(() {
                if (_setRh < 70) _setRh += 1;
              }),
            ),
            const SizedBox(height: 16),
            _toggleTile(
              label: 'System on/off',
              value: _powerOn,
              onChanged: (v) => setState(() => _powerOn = v),
            ),
            _toggleTile(
              label: 'Night mode',
              value: _nightMode,
              onChanged: (v) => setState(() => _nightMode = v),
            ),
            _toggleTile(
              label: 'Fumigation',
              value: _fumigation,
              onChanged: (v) => setState(() => _fumigation = v),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Surgery timer',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      _fmtTime(_surgerySeconds),
                      style: monoStyle(size: 32),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _toggleSurgeryTimer,
                          child: Text(_surgeryTimer != null ? 'Stop' : 'Start'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _resetSurgeryTimer,
                          child: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final sp = context.read<SystemsProvider>();
                final rp = context.read<RequestsProvider>();
                sp.updateSetPoints(_system.id,
                    tempSet: _setTemp, rhSet: _setRh);
                rp.addGeneralRequest(
                  systemId: _system.id,
                  systemName: _system.name,
                  type: 'Set-point',
                  description:
                      'Change to ${_setTemp.toStringAsFixed(1)} °C / $_setRh %',
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Set-point request sent: ${_setTemp.toStringAsFixed(1)} °C / $_setRh %',
                    ),
                  ),
                );
              },
              child: const Text('Send set-point request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actualCard({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 6),
          Text(value, style: monoStyle(size: 24)),
        ],
      ),
    );
  }

  Widget _stepperCard({
    required String title,
    required String valueText,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _roundBtn(Icons.remove, onMinus),
              Text(valueText, style: monoStyle(size: 28)),
              _roundBtn(Icons.add, onPlus),
            ],
          ),
        ],
      ),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.line, width: 1.5),
        ),
        child: Icon(icon, color: AppColors.navy900),
      ),
    );
  }

  Widget _toggleTile({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 15, color: AppColors.ink)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.navy900,
          ),
        ],
      ),
    );
  }
}