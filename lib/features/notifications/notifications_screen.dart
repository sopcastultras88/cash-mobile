import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';

/// Имитация push-уведомления о дополнительном назначении филиала.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final assignment = state.pendingAssignment;
    final t = Theme.of(context);

    if (assignment == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 34, color: t.colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 10),
            Text(context.l10n.noAssignments,
                style: t.textTheme.bodyMedium
                    ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.55))),
          ],
        ),
      );
    }

    final branch = state.branchOf(assignment.branchId);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.notifications_active, size: 16, color: Color(0xFF2F81F7)),
            const SizedBox(width: 6),
            Text(context.l10n.appTitle + ' · ' + assignment.createdAt,
                style: t.textTheme.bodySmall
                    ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
            const Spacer(),
            Text(context.l10n.newAssignment,
                style: t.textTheme.bodySmall?.copyWith(color: const Color(0xFF2F81F7), fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(branch?.name ?? assignment.branchId,
                    style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(
                  (branch?.kind == 'pickup' ? context.l10n.branchPickup : context.l10n.branchDelivery),
                  style: t.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (branch != null)
                  for (final stack in branch.amounts)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Text(stack.currency, style: t.textTheme.bodySmall),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              stack.lines.map((l) => l.nominal.toString() + ' × ' + l.count.toString()).join(', '),
                              style: t.textTheme.bodySmall
                                  ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
                            ),
                          ),
                          Text(money(stack.total, stack.currency),
                              style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(context.l10n.assignedByLabel + ': ' + assignment.assignedBy,
                        style: t.textTheme.bodySmall
                            ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                  ],
                ),
                if (assignment.note.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(assignment.note,
                      style: t.textTheme.bodySmall
                          ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => _accept(context, state),
          child: Text(context.l10n.acceptAssignment),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => _decline(context, state),
          child: Text(context.l10n.rejectAssignment),
        ),
      ],
    );
  }

  void _accept(BuildContext context, AppState state) {
    state.acceptAssignment();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.assignmentAccepted)));
  }

  Future<void> _decline(BuildContext context, AppState state) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => _DeclineDialog(),
    );
    if (result == null || !context.mounted) return;
    state.rejectAssignment(result);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.assignmentRejected)));
  }
}

class _DeclineDialog extends StatefulWidget {
  @override
  State<_DeclineDialog> createState() => _DeclineDialogState();
}

class _DeclineDialogState extends State<_DeclineDialog> {
  String _reason = 'not_suitable';
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final options = <String, String>{
      'not_suitable': l.reasonNotSuitable,
      'out_of_route': l.reasonOutOfRoute,
      'no_time': l.reasonNoTime,
      'other': l.reasonOther,
    };
    return AlertDialog(
      title: Text(l.rejectReasonTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final entry in options.entries)
              RadioListTile<String>(
                value: entry.key,
                groupValue: _reason,
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(entry.value),
                onChanged: (v) => setState(() => _reason = v ?? _reason),
              ),
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: InputDecoration(labelText: l.noteLabel),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.cancel)),
        FilledButton(
          onPressed: () {
            final note = _note.text.trim();
            Navigator.of(context).pop(note.isEmpty ? _reason : _reason + ':' + note);
          },
          child: Text(l.sendReject),
        ),
      ],
    );
  }
}
