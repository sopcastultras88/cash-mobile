import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../../core/models.dart';
import '../../core/ui.dart';
import 'point_detail_screen.dart';

/// Остановка маршрута, связанная с точкой из данных.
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

  LatLng get latLng => LatLng(pos.lat, pos.lon);
}

class RouteScreen extends StatefulWidget {
  const RouteScreen({super.key});

  @override
  State<RouteScreen> createState() => _RouteScreenState();
}

class _RouteScreenState extends State<RouteScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  final MapController _map = MapController();
  int? _selected;
  bool _realMap = true;
  int _tileErrors = 0;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _map.dispose();
    super.dispose();
  }

  List<StopView> _stops(AppState state) {
    final route = state.myRoute;
    final data = state.data;
    if (route == null || data == null) return const [];
    final out = <StopView>[];
    for (final s in route.stops) {
      String address = '—';
      var pos = const GeoPos(40.3950, 49.8700);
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
      return EmptyState(icon: Icons.route_outlined, title: context.l10n.emptyList);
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
              const SizedBox(width: 18),
              _counter(context, left.toString(), context.l10n.remainingLabel, t.colorScheme.primary),
              const SizedBox(width: 18),
              _counter(context, problem.toString(), context.l10n.problemsLabel, const Color(0xFFF85149)),
              const Spacer(),
              IconButton(
                tooltip: _realMap ? 'Схема' : 'Карта',
                onPressed: () => setState(() => _realMap = !_realMap),
                icon: Icon(_realMap ? Icons.grid_on : Icons.map_outlined),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: Stack(
            children: [
              if (_realMap) _realMapWidget(stops) else _schematicMap(stops, t),
              if (_realMap && _tileErrors >= 4)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF161B22).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Карта недоступна без сети — показана схема маршрута',
                      style: TextStyle(fontSize: 12, color: Color(0xFFE6EDF3)),
                    ),
                  ),
                ),
            ],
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
        if (selected != null) _selectedBar(context, selected),
      ],
    );
  }

  Widget _realMapWidget(List<StopView> stops) {
    final points = stops.map((s) => s.latLng).toList();
    final center = LatLng(
      points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length,
      points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length,
    );

    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 11.6,
        minZoom: 9,
        maxZoom: 18,
        onTap: (_, __) => setState(() => _selected = null),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.sopcastultras.cash_mobile',
          maxZoom: 19,
          errorTileCallback: (tile, error, stackTrace) {
            _tileErrors++;
            if (_tileErrors == 4 && mounted) setState(() {});
          },
        ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: points,
              strokeWidth: 3,
              color: const Color(0xFF2F81F7).withValues(alpha: 0.75),
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (var i = 0; i < stops.length; i++)
              Marker(
                point: stops[i].latLng,
                width: 44,
                height: 44,
                child: _marker(stops[i], i),
              ),
          ],
        ),
        RichAttributionWidget(
          alignment: AttributionAlignment.bottomLeft,
          attributions: [TextSourceAttribution('OpenStreetMap contributors')],
        ),
      ],
    );
  }

  Widget _marker(StopView view, int index) {
    final color = statusColor(context, view.stop.status);
    final active = view.stop.status == PointStatus.active;
    final selected = _selected == index;
    final sized = SizedBox(
      width: 44,
      height: 44,
      child: Center(
        child: Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? Colors.white : Colors.white.withValues(alpha: 0.85),
              width: selected ? 3 : 2,
            ),
            boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 1))],
          ),
          child: Text(
            view.stop.seq.toString(),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF0B0F14)),
          ),
        ),
      ),
    );

    if (!active) {
      return GestureDetector(onTap: () => _openStop(view, index), child: sized);
    }
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 26 + _pulse.value * 14,
            height: 26 + _pulse.value * 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.22 * (1 - _pulse.value)),
            ),
          ),
          GestureDetector(onTap: () => _openStop(view, index), child: child),
        ],
      ),
      child: sized,
    );
  }

  Widget _schematicMap(List<StopView> stops, ThemeData t) {
    return GestureDetector(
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
    );
  }

  void _openStop(StopView view, int index) {
    setState(() => _selected = index);
    if (view.stop.status == PointStatus.active) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PointDetailScreen(seq: view.stop.seq),
      ));
    }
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
      onTap: () => _openStop(view, index),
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

  Widget _selectedBar(BuildContext context, StopView selected) {
    final t = Theme.of(context);
    return SafeArea(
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
                    selected.isBranch
                        ? 'Филиал'
                        : (selected.stop.type == PointType.atm ? 'Банкомат' : 'Терминал'),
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
    );
  }

  void _hitTest(BuildContext context, List<StopView> stops, Offset local) {
    final size = context.size ?? Size.zero;
    if (size.isEmpty) return;
    final box = _bounds(stops);
    for (var i = 0; i < stops.length; i++) {
      final p = _project(stops[i].pos, box, size);
      if ((p - local).distance < 26) {
        setState(() => _selected = i);
        return;
      }
    }
  }
}

/// Границы маршрута для схематичной отрисовки.
class _Bounds {
  final double minLat, maxLat, minLon, maxLon;
  const _Bounds(this.minLat, this.maxLat, this.minLon, this.maxLon);
}

_Bounds _bounds(List<StopView> stops) {
  var minLat = 90.0, maxLat = -90.0, minLon = 180.0, maxLon = -180.0;
  for (final s in stops) {
    minLat = math.min(minLat, s.pos.lat);
    maxLat = math.max(maxLat, s.pos.lat);
    minLon = math.min(minLon, s.pos.lon);
    maxLon = math.max(maxLon, s.pos.lon);
  }
  final padLat = math.max(0.01, (maxLat - minLat) * 0.18);
  final padLon = math.max(0.01, (maxLon - minLon) * 0.18);
  return _Bounds(minLat - padLat, maxLat + padLat, minLon - padLon, maxLon + padLon);
}

Offset _project(GeoPos pos, _Bounds b, Size size) {
  final x = (pos.lon - b.minLon) / (b.maxLon - b.minLon) * size.width;
  final y = (b.maxLat - pos.lat) / (b.maxLat - b.minLat) * size.height;
  return Offset(x, y);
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

    final box = _bounds(stops);
    final path = ui.Path();
    for (var i = 0; i < stops.length; i++) {
      final p = _project(stops[i].pos, box, size);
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
      final p = _project(s.pos, box, size);
      final color = _statusColor(s.stop.status);
      final isActive = s.stop.status == PointStatus.active;
      if (isActive) {
        canvas.drawCircle(
          p,
          14 + pulse * 10,
          Paint()..color = color.withValues(alpha: 0.22),
        );
      }
      if (selected == i) {
        canvas.drawCircle(
          p,
          22,
          Paint()
            ..color = accent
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
