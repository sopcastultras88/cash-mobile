import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../branches/branches_screen.dart';
import '../terminals/terminals_screen.dart';
import 'atm_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brigade = state.brigade;
    final t = Theme.of(context);
    final atms = state.myAtms;
    final terminals = state.myTerminals;
    final branches = state.myBranches;
    final route = state.myRoute;
    final routesCount = state.myRoutes.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (brigade != null)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.user?.name ?? '',
                        style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(brigade.name + ' · ' + brigade.vehicle,
                        style: t.textTheme.bodySmall
                            ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: t.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(context.l10n.today,
                    style: TextStyle(fontSize: 12, color: t.colorScheme.primary, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        const SizedBox(height: 16),
        Card(
          child: InkWell(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AtmListScreen())),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F81F7).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.notifications_active_outlined,
                        size: 19, color: Color(0xFF2F81F7)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.l10n.newAssignment,
                            style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text('Филиал Ясамал · приём',
                            style: t.textTheme.bodySmall
                                ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1000
              ? 4
              : constraints.maxWidth >= 680
                  ? 3
                  : 2;
          return GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: columns >= 4 ? 1.5 : 1.35,
            children: [
            _tile(context, Icons.local_atm, context.l10n.atms, atms.length,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const AtmListScreen()))),
            _tile(context, Icons.point_of_sale_outlined, context.l10n.terminals, terminals.length,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const TerminalsScreen()))),
            _tile(context, Icons.account_balance_outlined, context.l10n.branches, branches.length,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const BranchesScreen()))),
              _tile(context, Icons.route_outlined, context.l10n.routes, routesCount,
                  onTap: () => _soon(context)),
            ],
          );
        }),
        const SizedBox(height: 18),
        if (route != null) _routeSummary(context, route),
      ],
    );
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Раздел появится в следующий день работы')),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, int count, {required VoidCallback onTap}) {
    final t = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 22, color: t.colorScheme.primary),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(count.toString(),
                      style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  Text(label,
                      style: t.textTheme.bodySmall
                          ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _routeSummary(BuildContext context, RoutePlan route) {
    final t = Theme.of(context);
    final done = route.stops.where((s) => s.status == PointStatus.done).length;
    final problem = route.stops.where((s) => s.status == PointStatus.problem).length;
    final left = route.stops.length - done - problem;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(route.name, style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: [
                _metric(context, done.toString(), context.l10n.progressLabel, const Color(0xFF3FB950)),
                const SizedBox(width: 18),
                _metric(context, left.toString(), context.l10n.remainingLabel, t.colorScheme.primary),
                const SizedBox(width: 18),
                _metric(context, problem.toString(), context.l10n.problemsLabel, const Color(0xFFF85149)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(BuildContext context, String value, String label, Color color) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
        Text(label, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
      ],
    );
  }
}
