import 'package:flutter_test/flutter_test.dart';
import 'package:cash_mobile/core/models.dart';
import 'package:cash_mobile/core/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  bool inBaku(GeoPos p) =>
      p.lat > 40.2 && p.lat < 40.7 && p.lon > 49.5 && p.lon < 50.1;

  test('Каждая остановка маршрута связана с точкой и имеет координаты Баку', () async {
    final data = await Repository().load();
    final route = data.routeFor('br-1')!;
    for (final stop in route.stops) {
      switch (stop.type) {
        case PointType.atm:
          final a = data.atms.firstWhere((e) => e.id == stop.pointId);
          expect(inBaku(a.pos), isTrue, reason: a.id);
          break;
        case PointType.terminal:
          final t = data.terminals.firstWhere((e) => e.id == stop.pointId);
          expect(inBaku(t.pos), isTrue, reason: t.id);
          break;
        case PointType.branch:
          final b = data.branches.firstWhere((e) => e.id == stop.pointId);
          expect(inBaku(b.pos), isTrue, reason: b.id);
          break;
      }
    }
  });

  test('Все точки данных лежат в границах Баку', () async {
    final data = await Repository().load();
    expect(data.atms.every((a) => inBaku(a.pos)), isTrue);
    expect(data.terminals.every((t) => inBaku(t.pos)), isTrue);
    expect(data.branches.every((b) => inBaku(b.pos)), isTrue);
  });

  test('Счётчики маршрута бригады 1: выполнено 3, проблема 1', () async {
    final data = await Repository().load();
    final stops = data.routeFor('br-1')!.stops;
    expect(stops.where((s) => s.status.name == 'done').length, 3);
    expect(stops.where((s) => s.status.name == 'problem').length, 1);
    expect(stops.where((s) => s.status.name == 'active').length, 1);
  });
}
