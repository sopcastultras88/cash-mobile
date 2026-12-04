import 'package:flutter_test/flutter_test.dart';
import 'package:cash_mobile/core/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Заглушки читаются из assets: состав совпадает с согласованным', () async {
    final data = await Repository().load();
    expect(data.brigades.length, 2);
    expect(data.atms.length, 9);
    // 90 терминалов закреплены за бригадой 1 и 12 за бригадой 2 — так видно правило видимости.
    expect(data.terminals.length, 102);
    expect(data.terminals.where((t) => t.brigadeId == 'br-1').length, 90);
    expect(data.terminals.where((t) => t.brigadeId == 'br-2').length, 12);
    expect(data.branches.length, 5);
    expect(data.assignments.length, 1);
    expect(data.routes.length, 3);
  });

  test('Авторизация: верный пароль пускает, неверный нет', () async {
    final repo = Repository();
    final data = await repo.load();
    expect(repo.authenticate(data, 'cashier.a', 'demo')?.name, 'Кассир A');
    expect(repo.authenticate(data, 'Cashier.B', 'demo')?.name, 'Кассир B');
    expect(repo.authenticate(data, 'cashier.a', 'wrong'), isNull);
    expect(repo.authenticate(data, 'nobody', 'demo'), isNull);
  });

  test('Маршрут бригады 1 начинается с активной точки', () async {
    final data = await Repository().load();
    final route = data.routeFor('br-1');
    expect(route, isNotNull);
    expect(route!.stops.length, 7);
    expect(route.stops.first.seq, 1);
    expect(route.stops.any((s) => s.status.name == 'active'), isTrue);
  });
}
