import 'package:flutter/material.dart';

import 'package:symmetry_establishment/app/resources/color.dart';
import 'package:symmetry_establishment/app/resources/font_manager.dart';
import 'package:symmetry_establishment/modules/establishment/data/api/managers/establishment_manager/order_hold_manager.dart';
import 'package:symmetry_establishment/modules/establishment/data/models/establishment_data/company_identity/order_hold_settings.dart';

/// Task 3.3: Establishment → Visits. The agency's two On/Off switches for
/// holding a Physician Order's visits until the physician signs it. Each
/// switch saves at once; a refused save (not an admin) turns it back.
class OrderHoldSwitches extends StatefulWidget {
  const OrderHoldSwitches({super.key, this.load = getOrderHoldSettings, this.save = saveOrderHoldSettings});

  /// The API calls; tests pass their own.
  final Future<OrderHoldSettings> Function(BuildContext) load;
  final Future<OrderHoldSettings> Function(BuildContext, OrderHoldSettings) save;

  @override
  State<OrderHoldSwitches> createState() => _OrderHoldSwitchesState();
}

class _OrderHoldSwitchesState extends State<OrderHoldSwitches> {
  OrderHoldSettings _settings = const OrderHoldSettings();
  bool _loading = true;
  bool _saving = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _retry() {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await widget.load(context);
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _loading = false;
        _loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = 'The order hold settings could not be loaded.';
      });
    }
  }

  Future<void> _save(OrderHoldSettings next) async {
    final before = _settings;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _settings = next;
      _saving = true;
    });
    try {
      final saved = await widget.save(context, next);
      if (!mounted) return;
      setState(() => _settings = saved);
      messenger.showSnackBar(const SnackBar(content: Text('Order hold setting saved.')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _settings = before);
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !_loading && !_saving && _loadError == null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Physician Order hold',
                style: TextStyle(fontSize: FontSize.s14, fontWeight: FontWeight.w600, color: ColorManager.mediumgrey),
              ),
              const SizedBox(width: 8),
              if (_loading || _saving)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(strokeWidth: 2, color: ColorManager.blueprime),
                ),
            ],
          ),
          const SizedBox(height: 4),
          if (_loadError != null)
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(_loadError!, style: TextStyle(fontSize: FontSize.s12, color: Colors.red)),
                TextButton(
                  onPressed: _retry,
                  child: Text('Try again', style: TextStyle(fontSize: FontSize.s12, color: ColorManager.blueprime)),
                ),
              ],
            )
          else
            Text(
              'Held visits get no clinician until the physician signs the order (a verbal order counts as signed). '
              'Wound care orders always wait. Supplies and medication changes never wait.',
              style: TextStyle(fontSize: FontSize.s12, color: ColorManager.mediumgrey),
            ),
          const SizedBox(height: 8),
          // Not shown until loaded: "Off" would look like the saved setting.
          if (!_loading && _loadError == null)
            Wrap(
              spacing: 32,
              runSpacing: 4,
              children: [
                _SwitchRow(
                  label: 'Hold frequency visits',
                  tooltip: 'Visits added by a Physician Order\'s Edit Frequencies wait for the signature.',
                  value: _settings.holdFrequencyVisits,
                  onChanged: enabled ? (v) => _save(_settings.copyWith(holdFrequencyVisits: v)) : null,
                ),
                _SwitchRow(
                  label: 'Hold a new discipline\'s first visit',
                  tooltip: 'The first visit of a discipline added by a Physician Order waits for the signature.',
                  value: _settings.holdNewDisciplineFirstVisit,
                  onChanged: enabled ? (v) => _save(_settings.copyWith(holdNewDisciplineFirstVisit: v)) : null,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.tooltip, required this.value, required this.onChanged});

  final String label;
  final String tooltip;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: ColorManager.blueprime,
          ),
          const SizedBox(width: 4),
          Text(
            '$label: ${value ? 'On' : 'Off'}',
            style: TextStyle(fontSize: FontSize.s12, color: ColorManager.mediumgrey),
          ),
        ],
      ),
    );
  }
}
