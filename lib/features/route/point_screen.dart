import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';

class PointScreen extends StatefulWidget {
  const PointScreen({
    super.key,
    required this.pointId,
    required this.address,
    required this.type,
    required this.status,
    required this.seq,
    this.orderAmount = 0,
    this.currency = 'AZN',
    this.planned = '',
  });

  final String pointId;
  final String address;
  final PointType type;
  final PointStatus status;
  final int seq;
  final int orderAmount;
  final String currency;
  final String planned;

  @override
  State<PointScreen> createState() => _PointScreenState();
}

class _PointScreenState extends State<PointScreen> {
  XFile? _photo;
  String _reason = '';
  final _note = TextEditingController();
  bool _collected = true;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final source = kIsWeb ? ImageSource.gallery : ImageSource.camera;
    try {
      final picked = await picker.pickImage(source: source, maxWidth: 1600, imageQuality: 80);
      if (picked != null && mounted) {
        setState(() => _photo = picked);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.photoAttached)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(kIsWeb ? context.l10n.chooseFile : context.l10n.takePhoto)),
      );
    }
  }

  Future<void> _submit() async {
    final state = context.read<AppState>();
    final status = _collected ? PointStatus.done : PointStatus.problem;
    await state.applyResult(
      pointId: widget.pointId,
      status: status,
      reason: _collected ? null : _reason,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      photoPath: _photo?.path,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.doneMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final status = context.watch<AppState>().statusOf(widget.pointId);
    final canAct = status == PointStatus.active;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.pointCard)),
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
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: statusColor(context, status).withValues(alpha: 0.15),
                        child: Text(widget.seq.toString(),
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: statusColor(context, status))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(widget.pointId,
                            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      StatusChip(status: status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _row(context, Icons.place_outlined, context.l10n.addressLabel, widget.address),
                  const SizedBox(height: 8),
                  _row(context, Icons.category_outlined, 'Тип', _typeLabel(context)),
                  if (widget.orderAmount > 0) ...[
                    const SizedBox(height: 8),
                    _row(context, Icons.payments_outlined, context.l10n.orderTitle,
                        money(widget.orderAmount, widget.currency)),
                  ],
                  if (widget.planned.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _row(context, Icons.schedule_outlined, context.l10n.plannedTime, widget.planned),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (canAct) ...[
            FilledButton.icon(
              onPressed: () => _openResult(context),
              icon: const Icon(Icons.login),
              label: Text(context.l10n.arrived),
            ),
          ] else
            Text(
              status == PointStatus.done
                  ? context.l10n.cashCollected
                  : status == PointStatus.problem
                      ? context.l10n.hasProblem
                      : context.l10n.statusPending,
              style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
            ),
        ],
      ),
    );
  }

  String _typeLabel(BuildContext context) {
    switch (widget.type) {
      case PointType.atm:
        return context.l10n.atms;
      case PointType.terminal:
        return context.l10n.terminals;
      case PointType.branch:
        return context.l10n.branches;
    }
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    final t = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: t.colorScheme.onSurface.withValues(alpha: 0.45)),
        const SizedBox(width: 8),
        SizedBox(
          width: 82,
          child: Text(label,
              style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.55))),
        ),
        Expanded(child: Text(value, style: t.textTheme.bodyMedium)),
      ],
    );
  }

  void _openResult(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.pointCard + ' · ' + widget.pointId,
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(context.l10n.cashCollected), icon: const Icon(Icons.check_circle_outline, size: 16)),
                  ButtonSegment(value: false, label: Text(context.l10n.hasProblem), icon: const Icon(Icons.report_outlined, size: 16)),
                ],
                selected: {_collected},
                onSelectionChanged: (s) => setSheet(() => _collected = s.first),
              ),
              const SizedBox(height: 14),
              if (!_collected) ...[
                DropdownButtonFormField<String>(
                  initialValue: _reason.isEmpty ? null : _reason,
                  decoration: InputDecoration(labelText: context.l10n.reasonLabel),
                  items: [
                    context.l10n.reasonNotWorking,
                    context.l10n.reasonNoCash,
                    context.l10n.reasonWrongAddress,
                    context.l10n.reasonOther,
                  ].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setSheet(() => _reason = v ?? ''),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _note,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: context.l10n.noteLabel),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    await _pickPhoto();
                    setSheet(() {});
                  },
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: Text(_photo == null ? context.l10n.addPhoto : context.l10n.photoAttached),
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 6),
              FilledButton(
                onPressed: (!_collected && _reason.isEmpty) ? null : _submit,
                child: Text(context.l10n.confirm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
