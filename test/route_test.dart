import 'package:flutter_test/flutter_test.dart';
import 'package:cash_mobile/core/models.dart';
import 'package:cash_mobile/core/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Каждая остановка маршрута связана с существующей точкой и имеет координаты', () async {
    final data = await Repository().load();
    final route = data.routeFor('br-1')!;
    for (final stop in route.stops) {
      switch (stop.type) {
        case PointType.atm:
          final a = data.atms.firstWhere((e) => e.id == stop.pointId);
          expect(a.pos.x, inInclusiveRange(0, 1));
          expect(a.pos.y, inInclusiveRange(0, 1));
          break;
        case PointType.terminal:
          final t = data.terminals.firstWhere((e) => e.id == stop.pointId);
          expect(t.pos.x, inInclusiveRange(0, 1));
          break;
        case PointType.branch:
          final b = data.branches.firstWhere((e) => e.id == stop.pointId);
          expect(b.pos.x, inInclusiveRange(0, 1));
          break;
      }
    }
  });

  test('Счётчики маршрута бригады 1: выполнено 3, проблема 1', () async {
    final data = await Repository().load();
    final stops = data.routeFor('br-1')!.stops;
    expect(stops.where((s) => s.status.name == 'done').length, 3);
    expect(stops.where((s) => s.status.name == 'problem').length, 1);
    expect(stops.where((s) => s.status.name == 'active').length, 1);
  });
}
