import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';

/// Карточка остановки: прибытие, результат инкассации или фиксация проблемы.
class PointDetailScreen extends StatefulWidget {
  const PointDetailScreen({super.key, required this.seq});

  final int seq;

  @override
  State<PointDetailScreen> createState() => _PointDetailScreenState();
}

class _PointDetailScreenState extends State<PointDetailScreen> {
  bool _arrived = false;
  String? _arrivedAt;
  bool _success = true;
  String? _reason;
  String? _photoPath;
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String? _address(AppState state) {
    final data = state.data;
    final route = state.myRoute;
    if (data == null || route == null) return null;
    for (final s in route.stops) {
      if (s.seq != widget.seq) continue;
      if (s.type == PointType.atm) {
        for (final a in data.atms) {
          if (a.id == s.pointId) return a.address;
        }
      } else if (s.type == PointType.terminal) {
        for (final t in data.terminals) {
          if (t.id == s.pointId) return t.address;
        }
      } else {
        for (final b in data.branches) {
          if (b.id == s.pointId) return b.name;
        }
      }
    }
    return null;
  }

  int _orderAmount(AppState state) {
    final data = state.data;
    final route = state.myRoute;
    if (data == null || route == null) return 0;
    for (final s in route.stops) {
      if (s.seq != widget.seq || s.type != PointType.atm) continue;
      for (final a in data.atms) {
        if (a.id == s.pointId) return a.orderAmount;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final route = state.myRoute;
    final t = Theme.of(context);
    RouteStop? stop;
    if (route != null) {
      for (final s in route.stops) {
        if (s.seq == widget.seq) stop = s;
      }
    }
    if (stop == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.l10n.emptyList)));
    }

    final amount = _orderAmount(state);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.pointTitle + ' · ' + stop.pointId)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(stop.pointId, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      StatusChip(status: stop.status, compact: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(_address(state) ?? '',
                      style: t.textTheme.bodySmall
                          ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.65))),
                  const SizedBox(height: 10),
                  _detailRow(context, context.l10n.pointTitle, _typeLabel(context, stop.type)),
                  _detailRow(context, context.l10n.brigadeLabel, state.brigade?.name ?? '—'),
                  _detailRow(context, context.l10n.taskType, context.l10n.taskCollection),
                  if (_arrivedAt != null)
                    _detailRow(context, context.l10n.arrivedAt, _arrivedAt!),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(context.l10n.amountLabel + ': ' + money(amount, 'AZN'),
                          style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Text('№ ' + stop.seq.toString(), style: t.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!_arrived)
            FilledButton(
              onPressed: () => setState(() {
                _arrived = true;
                final now = DateTime.now();
                _arrivedAt = now.hour.toString().padLeft(2, '0') + ':' + now.minute.toString().padLeft(2, '0');
              }),
              child: Text(context.l10n.arrived),
            )
          else
            _resultBlock(context, state, t),
        ],
      ),
    );
  }

  String _typeLabel(BuildContext context, PointType type) {
    switch (type) {
      case PointType.atm:
        return context.l10n.pointTypeAtm;
      case PointType.terminal:
        return context.l10n.pointTypeTerminal;
      case PointType.branch:
        return context.l10n.pointTypeBranch;
    }
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(label,
              style: t.textTheme.bodySmall
                  ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.55))),
          const SizedBox(width: 10),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                style: t.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _resultBlock(BuildContext context, AppState state, ThemeData t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.resultTitle, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(context.l10n.incassated), icon: const Icon(Icons.check_circle_outline, size: 16)),
            ButtonSegment(value: false, label: Text(context.l10n.hasProblem), icon: const Icon(Icons.error_outline, size: 16)),
          ],
          selected: {_success},
          onSelectionChanged: (s) => setState(() => _success = s.first),
        ),
        const SizedBox(height: 16),
        if (_success)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.payments_outlined, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.l10n.amountLabel + ': ' + money(_orderAmount(state), 'AZN') + ' · подтверждено кассиром',
                      style: t.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          DropdownButtonFormField<String>(
            initialValue: _reason,
            decoration: InputDecoration(labelText: context.l10n.reasonLabel),
            items: [
              DropdownMenuItem(value: 'atm_down', child: Text(context.l10n.reasonAtmDown)),
              DropdownMenuItem(value: 'no_access', child: Text(context.l10n.reasonNoAccess)),
              DropdownMenuItem(value: 'cash_diff', child: Text(context.l10n.reasonCashDiff)),
              DropdownMenuItem(value: 'other', child: Text(context.l10n.reasonOther)),
            ],
            onChanged: (v) => setState(() => _reason = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLines: 3,
            decoration: InputDecoration(labelText: context.l10n.noteLabel),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickPhoto,
            icon: Icon(_photoPath == null ? Icons.add_a_photo_outlined : Icons.check_circle_outline),
            label: Text(_photoPath == null ? context.l10n.addPhoto : context.l10n.photoAdded),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _saving ? null : () => _confirm(context, state),
          child: _saving
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.l10n.confirm),
        ),
      ],
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final source = kIsWeb ? ImageSource.gallery : ImageSource.camera;
    final file = await picker.pickImage(source: source, maxWidth: 1200, imageQuality: 80);
    if (file == null) return;
    setState(() => _photoPath = file.path);
  }

  Future<void> _confirm(BuildContext context, AppState state) async {
    if (!_success && _reason == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.needReason)));
      return;
    }
    setState(() => _saving = true);
    state.resolveStop(
      widget.seq,
      success: _success,
      reason: _success ? null : _reason,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      photoPath: _photoPath,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.problemSaved)));
    Navigator.of(context).pop();
  }
}
