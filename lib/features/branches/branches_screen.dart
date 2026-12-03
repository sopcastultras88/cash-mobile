import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';
import 'branch_detail_screen.dart';

class BranchesScreen extends StatelessWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final branches = state.myBranches;
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.branches + ' (' + branches.length.toString() + ')')),
      body: branches.isEmpty
          ? EmptyState(
              icon: Icons.account_balance_outlined,
              title: context.l10n.emptyList,
              hint: context.l10n.perBrigade,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: branches.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final b = branches[i];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => BranchDetailScreen(branchId: b.id))),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(b.name,
                                    style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              ),
                              _statusPill(context, b),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                b.kind == 'delivery'
                                    ? Icons.local_shipping_outlined
                                    : Icons.inventory_2_outlined,
                                size: 16,
                                color: t.colorScheme.onSurface.withValues(alpha: 0.55),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                b.kind == 'delivery' ? context.l10n.branchDelivery : context.l10n.branchPickup,
                                style: t.textTheme.bodySmall,
                              ),
                              const Spacer(),
                              Text(
                                b.amounts.map((a) => money(a.total, a.currency)).join(' · '),
                                style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _statusPill(BuildContext context, BranchPoint b) {
    final color = branchStatusColor(b.status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        branchStatusLabel(context, b.status),
        style: TextStyle(fontSize: 11.5, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
