import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';
import '../route/point_screen.dart';

class AtmListScreen extends StatelessWidget {
  const AtmListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final atms = state.myAtms;
    final t = Theme.of(context);
    final done = atms.where((a) => a.status == PointStatus.done).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.atms + ' (' + atms.length.toString() + ')'),
      ),
      body: atms.isEmpty
          ? EmptyState(
              icon: Icons.local_atm,
              title: context.l10n.emptyList,
              hint: context.l10n.perBrigade,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: atms.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        Text(
                          context.l10n.progressLabel + ': ' + done.toString() + ' / ' + atms.length.toString(),
                          style: t.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: t.colorScheme.onSurface.withValues(alpha: 0.75),
                          ),
                        ),
                        const Spacer(),
                        Text(context.l10n.perBrigade,
                            style: t.textTheme.bodySmall
                                ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.5))),
                      ],
                    ),
                  );
                }
                final atm = atms[index - 1];
                return _atmCard(context, atm);
              },
            ),
    );
  }

  Widget _atmCard(BuildContext context, AtmPoint atm) {
    final t = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PointScreen(
            pointId: atm.id,
            address: atm.address,
            type: PointType.atm,
            status: context.read<AppState>().statusOf(atm.id),
            seq: 0,
            orderAmount: atm.orderAmount,
            currency: atm.currency,
            planned: atm.planned,
          ),
        )),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(atm.id,
                      style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  StatusChip(status: atm.status, compact: true),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.place_outlined,
                      size: 15, color: t.colorScheme.onSurface.withValues(alpha: 0.5)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(atm.address,
                        style: t.textTheme.bodySmall
                            ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.7))),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(context.l10n.orderAmount + ': ' + money(atm.orderAmount, atm.currency),
                      style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  if (atm.planned.isNotEmpty)
                    Text(context.l10n.plannedTime + ' ' + atm.planned,
                        style: t.textTheme.bodySmall
                            ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.5))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
