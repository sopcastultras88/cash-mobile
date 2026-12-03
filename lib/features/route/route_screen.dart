import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';
import 'point_detail_screen.dart';

/// Одна остановка маршрута, уже связанная с точкой из данных.
class StopView {
  final RouteStop stop;
  final String id;
  final String address;
  final GeoPos pos;
  final bool isBranch;
  const StopView({
    required this.stop,
    required this.id,
    required this.address,
    required this.pos,
    required this.isBranch,
  });
}

class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key});

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  int? _selected;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  List<StopView> _stops(AppState state) {
    final route = state.myRoute;
    final data = state.data;
    if (route == null || data == null) return const [];
    final out = <StopView>[];
    for (final s in route.stops) {
      String address = '—';
      GeoPos pos = const GeoPos(0.5, 0.5);
      var isBranch = false;
      if (s.type == PointType.atm) {
        for (final a in data.atms) {
          if (a.id == s.pointId) {
            address = a.address;
            pos = a.pos;
          }
        }
      } else if (s.type == PointType.terminal) {
        for (final t in data.terminals) {
          if (t.id == s.pointId) {
            address = t.address;
            pos = t.pos;
          }
        }
      } else {
        for (final b in data.branches) {
          if (b.id == s.pointId) {
            address = b.name;
            pos = b.pos;
            isBranch = true;
          }
        }
      }
      out.add(StopView(stop: s, id: s.pointId, address: address, pos: pos, isBranch: isBranch));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final stops = _stops(state);
    final t = Theme.of(context);

    if (stops.isEmpty) {
      return Center(child: Text(context.l10n.emptyList));
    }

    final done = stops.where((s) => s.stop.status == PointStatus.done).length;
    final problem = stops.where((s) => s.stop.status == PointStatus.problem).length;
    final left = stops.length - done - problem;
    final selected = _selected == null ? null : stops[_selected!];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: t.colorScheme.surface.withValues(alpha: 0.6),
          child: Row(
            children: [
              _counter(context, done.toString(), context.l10n.progressLabel, const Color(0xFF3FB950)),
              const SizedBox(width: 20),
              _counter(context, left.toString(), context.l10n.remainingLabel, t.colorScheme.primary),
              const SizedBox(width: 20),
              _counter(context, problem.toString(), context.l10n.problemsLabel, const Color(0xFFF85149)),
              const Spacer(),
              Text(state.myRoute?.name ?? '', style: t.textTheme.bodySmall),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) => GestureDetector(
              onTapUp: (details) => _hitTest(context, stops, details.localPosition),
              child: CustomPaint(
                size: Size.infinite,
                painter: _RouteMapPainter(
                  stops: stops,
                  pulse: _pulse.value,
                  selected: _selected,
                  accent: t.colorScheme.primary,
                  bg: t.scaffoldBackgroundColor,
                  grid: t.dividerColor,
                  panel: t.colorScheme.surface,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            itemCount: stops.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) => _stopTile(context, stops[i], i),
          ),
        ),
        if (selected != null)
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: t.colorScheme.surface,
                border: Border(top: BorderSide(color: t.dividerColor)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(selected.id + ' · ' + selected.address,
                            style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                          selected.isBranch ? 'Филиал' : (selected.stop.type == PointType.atm ? 'Банкомат' : 'Терминал'),
                          style: t.textTheme.bodySmall
                              ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  if (selected.stop.status == PointStatus.active)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => PointDetailScreen(seq: selected.stop.seq),
                      )),
                      child: Text(context.l10n.openPoint, style: const TextStyle(fontSize: 12)),
                    )
                  else
                    StatusChip(status: selected.stop.status, compact: true),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _counter(BuildContext context, String value, String label, Color color) {
    final t = Theme.of(context);
    return Row(
      children: [
        Text(value, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color)),
        const SizedBox(width: 5),
        Text(label, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
      ],
    );
  }

  Widget _stopTile(BuildContext context, StopView view, int index) {
    final t = Theme.of(context);
    final active = view.stop.status == PointStatus.active;
    final selected = _selected == index;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        setState(() => _selected = selected ? null : index);
        if (view.stop.status == PointStatus.active) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => PointDetailScreen(seq: view.stop.seq),
          ));
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? t.colorScheme.primary.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? t.colorScheme.primary.withValues(alpha: 0.5) : t.dividerColor,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: statusColor(context, view.stop.status).withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Text(view.stop.seq.toString(),
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: statusColor(context, view.stop.status))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(view.id, style: t.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(view.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.bodySmall
                          ?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
                ],
              ),
            ),
            StatusChip(status: view.stop.status, compact: true),
          ],
        ),
      ),
    );
  }

  void _hitTest(BuildContext context, List<StopView> stops, Offset local) {
    final size = context.size ?? Size.zero;
    if (size.isEmpty) return;
    for (var i = 0; i < stops.length; i++) {
      final dx = stops[i].pos.x * size.width;
      final dy = stops[i].pos.y * size.height;
      if ((Offset(dx, dy) - local).distance < 26) {
        setState(() => _selected = i);
        return;
      }
    }
  }
}

class _RouteMapPainter extends CustomPainter {
  _RouteMapPainter({
    required this.stops,
    required this.pulse,
    required this.selected,
    required this.accent,
    required this.bg,
    required this.grid,
    required this.panel,
  });

  final List<StopView> stops;
  final double pulse;
  final int? selected;
  final Color accent;
  final Color bg;
  final Color grid;
  final Color panel;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    final gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = 0.0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final road = Paint()
      ..color = grid.withValues(alpha: 0.9)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(0, size.height * 0.45), Offset(size.width, size.height * 0.52), road);
    canvas.drawLine(
        Offset(size.width * 0.35, 0), Offset(size.width * 0.42, size.height), road);

    // Линия маршрута по порядку остановок
    final path = Path();
    for (var i = 0; i < stops.length; i++) {
      final p = Offset(stops[i].pos.x * size.width, stops[i].pos.y * size.height);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < stops.length; i++) {
      final s = stops[i];
      final p = Offset(s.pos.x * size.width, s.pos.y * size.height);
      final color = _statusColor(s.stop.status);
      final isActive = s.stop.status == PointStatus.active;
      final isSelected = selected == i;

      if (isActive) {
        canvas.drawCircle(
          p,
          14 + pulse * 10,
          Paint()
            ..color = color.withValues(alpha: 0.22)
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          p,
          18 + pulse * 6,
          Paint()
            ..color = color.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
      if (isSelected) {
        canvas.drawCircle(
          p,
          23,
          Paint()
            ..color = accent.withValues(alpha: 0.9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }

      canvas.drawCircle(p, 12, Paint()..color = color);
      canvas.drawCircle(
        p,
        12,
        Paint()
          ..color = panel.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      final label = TextPainter(
        text: TextSpan(
          text: s.stop.seq.toString(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0B0F14)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, p - Offset(label.width / 2, label.height / 2));
    }
  }

  Color _statusColor(PointStatus s) {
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

  @override
  bool shouldRepaint(_RouteMapPainter old) =>
      old.pulse != pulse || old.selected != selected || old.stops.length != stops.length;
}
