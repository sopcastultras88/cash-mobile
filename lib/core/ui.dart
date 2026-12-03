import 'package:flutter/material.dart';

import 'l10n_ext.dart';
import 'models.dart';

/// Единые цвета статусов для обеих тем.
Color statusColor(BuildContext context, PointStatus s) {
  switch (s) {
    case PointStatus.active:
      return const Color(0xFF2F81F7);
    case PointStatus.done:
      return const Color(0xFF3FB950);
    case PointStatus.problem:
      return const Color(0xFFF85149);
    case PointStatus.pending:
      return const Color(0xFF8B949E);
  }
}

String statusLabel(BuildContext context, PointStatus s) {
  switch (s) {
    case PointStatus.active:
      return context.l10n.statusActive;
    case PointStatus.done:
      return context.l10n.statusDone;
    case PointStatus.problem:
      return context.l10n.statusProblem;
    case PointStatus.pending:
      return context.l10n.statusPending;
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.compact = false});

  final PointStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = statusColor(context, status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 3 : 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Text(
        statusLabel(context, status),
        style: TextStyle(fontSize: compact ? 11 : 12, color: c, fontWeight: FontWeight.w600),
      ),
    );
  }
}

String money(int amount, String currency) {
  final s = amount.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
    buf.write(s[i]);
  }
  return buf.toString() + ' ' + currency;
}

/// Цвет статуса филиала.
Color branchStatusColor(String status) {
  switch (status) {
    case 'completed':
    case 'confirmed':
      return const Color(0xFF3FB950);
    case 'in_transit':
      return const Color(0xFFD29922);
    case 'delivered':
    case 'handover':
      return const Color(0xFF2DD4BF);
    case 'accepted':
    case 'collected':
    case 'in_progress':
      return const Color(0xFF2F81F7);
    default:
      return const Color(0xFF8B949E);
  }
}

/// Подпись статуса филиала на текущем языке.
String branchStatusLabel(BuildContext context, String status) {
  switch (status) {
    case 'accepted':
    case 'collected':
      return context.l10n.acceptFunds;
    case 'in_progress':
      return context.l10n.inWork;
    case 'in_transit':
      return context.l10n.inTransit;
    case 'delivered':
      return context.l10n.delivered;
    case 'confirmed':
      return context.l10n.handoverDone;
    case 'handover':
      return context.l10n.fundsHanded;
    case 'completed':
      return context.l10n.completedStatus;
    default:
      return context.l10n.newStatus;
  }
}

/// Единое пустое состояние для списков.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.hint});

  final IconData icon;
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: t.colorScheme.onSurface.withValues(alpha: 0.25)),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: t.textTheme.bodyMedium
                    ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
            if (hint != null) ...[
              const SizedBox(height: 6),
              Text(hint!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.bodySmall
                      ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.45))),
            ],
          ],
        ),
      ),
    );
  }
}
