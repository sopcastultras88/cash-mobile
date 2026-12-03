import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';

class TerminalsScreen extends StatelessWidget {
  const TerminalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final terminals = state.myTerminals;
    final accepted = state.acceptedTerminalsCount;
    final t = Theme.of(context);
    final allAccepted = accepted == terminals.length && terminals.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.terminals + ' (' + terminals.length.toString() + ')')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            decoration: BoxDecoration(
              color: t.colorScheme.surface,
              border: Border(bottom: BorderSide(color: t.dividerColor)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.l10n.terminalsHint,
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      context.l10n.acceptedLabel + ': ' + accepted.toString() + ' / ' + terminals.length.toString(),
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: allAccepted ? null : () => _confirm(context, state, terminals.length),
                      icon: Icon(allAccepted ? Icons.check_circle : Icons.done_all, size: 18),
                      label: Text(context.l10n.acceptAll + ' (' + terminals.length.toString() + ')'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: terminals.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final term = terminals[i];
                return _tile(context, term);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, TerminalPoint term) {
    final t = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.dividerColor),
      ),
      child: Row(
        children: [
          Icon(
            term.accepted ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: term.accepted ? const Color(0xFF3FB950) : t.colorScheme.onSurface.withValues(alpha: 0.35),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(term.id, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                Text(term.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context, AppState state, int count) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.confirmTitle),
        content: Text(ctx.l10n.acceptQuestion + ' ' + count.toString() + ' шт.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ctx.l10n.yes)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    state.acceptAllTerminals();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.auditRecorded)));
  }
}
