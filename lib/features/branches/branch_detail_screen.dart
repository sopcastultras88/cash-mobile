import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';

class BranchDetailScreen extends StatelessWidget {
  const BranchDetailScreen({super.key, required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = Theme.of(context);
    BranchPoint? branch;
    for (final b in state.myBranches) {
      if (b.id == branchId) branch = b;
    }
    if (branch == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.l10n.emptyList)));
    }

    final steps = AppState.stepsFor(branch.kind);
    final currentIndex = steps.indexOf(branch.status);
    final isDone = branch.status == 'completed';

    return Scaffold(
      appBar: AppBar(title: Text(branch.name)),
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
                      Icon(
                        branch.kind == 'delivery'
                            ? Icons.local_shipping_outlined
                            : Icons.inventory_2_outlined,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        branch.kind == 'delivery' ? context.l10n.branchDelivery : context.l10n.branchPickup,
                        style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        branchStatusLabel(context, branch.status),
                        style: TextStyle(
                          color: branchStatusColor(branch.status),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  for (final stack in branch.amounts) ...[
                    Text(stack.currency,
                        style: t.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    for (final line in stack.lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          children: [
                            Text(line.nominal.toString() + ' × ' + line.count.toString(),
                                style: t.textTheme.bodySmall),
                            const Spacer(),
                            Text(money(line.total, stack.currency), style: t.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(context.l10n.totalLabel, style: t.textTheme.bodySmall),
                        const Spacer(),
                        Text(money(stack.total, stack.currency),
                            style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(context.l10n.branchFlow,
              style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    _step(context, steps[i], i, currentIndex),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (!isDone)
            FilledButton(
              onPressed: () {
                if (branch!.kind == 'delivery' && branch.status == 'delivered') {
                  _confirmWithOtp(context, state, branch);
                } else {
                  _advance(context, state, branch);
                }
              },
              child: Text(_buttonLabel(context, steps, currentIndex)),
            ),
          if (branch.kind == 'delivery' && branch.status == 'delivered') ...[
            const SizedBox(height: 10),
            Text(context.l10n.otpHint,
                style: t.textTheme.bodySmall
                    ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
          ],
        ],
      ),
    );
  }

  String _buttonLabel(BuildContext context, List<String> steps, int currentIndex) {
    if (currentIndex < 0 || currentIndex >= steps.length - 1) return context.l10n.completedStatus;
    final next = steps[currentIndex + 1];
    final key = AppState.stepLabelKey(next);
    switch (key) {
      case 'acceptFunds':
        return context.l10n.acceptFunds;
      case 'inWork':
        return context.l10n.inWork;
      case 'inTransit':
        return context.l10n.inTransit;
      case 'delivered':
        return context.l10n.delivered;
      case 'handoverDone':
        return context.l10n.confirmDelivery;
      case 'fundsHanded':
        return context.l10n.handOver;
      case 'completedStatus':
        return context.l10n.completedStatus;
      default:
        return context.l10n.nextStep;
    }
  }

  Widget _step(BuildContext context, String status, int index, int currentIndex) {
    final t = Theme.of(context);
    final done = index < currentIndex || currentIndex == -1;
    final current = index == currentIndex;
    final color = done ? const Color(0xFF3FB950) : (current ? t.colorScheme.primary : t.colorScheme.onSurface.withValues(alpha: 0.3));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? color : Colors.transparent,
              border: Border.all(color: color, width: 2),
            ),
            child: done
                ? const Icon(Icons.check, size: 11, color: Colors.white)
                : (current ? Center(child: Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: color))) : null),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              branchStatusLabel(context, status),
              style: t.textTheme.bodyMedium?.copyWith(
                fontWeight: current ? FontWeight.w700 : FontWeight.w400,
                color: index <= currentIndex || currentIndex == -1 ? null : t.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ),
          if (current)
            Text(context.l10n.stepCurrent,
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.primary)),
        ],
      ),
    );
  }

  /// Подтверждение филиала кодом: имитация OTP из мока.
  Future<void> _confirmWithOtp(BuildContext context, AppState state, BranchPoint branch) async {
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => const _OtpDialog(),
    );
    if (code == null || !context.mounted) return;
    if (code != '1234') {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.otpWrong)));
      return;
    }
    state.advanceBranch(branch.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.otpSuccess)));
  }

  void _advance(BuildContext context, AppState state, BranchPoint branch) {
    state.advanceBranch(branch.id);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.problemSaved)));
  }
}

class _OtpDialog extends StatefulWidget {
  const _OtpDialog();

  @override
  State<_OtpDialog> createState() => _OtpDialogState();
}

class _OtpDialogState extends State<_OtpDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.otpTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.l10n.otpPrompt, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            autofocus: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, letterSpacing: 10, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(counterText: ''),
            onSubmitted: (v) => Navigator.of(context).pop(v),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(context.l10n.otpConfirm),
        ),
      ],
    );
  }
}
