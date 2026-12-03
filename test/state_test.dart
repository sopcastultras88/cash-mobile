import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cash_mobile/core/app_state.dart';
import 'package:cash_mobile/core/models.dart';
import 'package:cash_mobile/core/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> ready() async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(Repository());
    await state.bootstrap();
    await state.signIn('cashier.a', 'demo');
    return state;
  }

  test('Успешная остановка закрывается и активирует следующую', () async {
    final state = await ready();
    final seq = state.activeStop!.seq;
    state.resolveStop(seq, success: true);

    final stops = state.myRoute!.stops;
    expect(stops.firstWhere((s) => s.seq == seq).status, PointStatus.done);
    final next = stops.where((s) => s.seq > seq && s.status == PointStatus.active);
    expect(next, isNotEmpty);
    expect(state.journal.first.success, isTrue);
  });

  test('Проблема сохраняется с причиной и не меняет статус на выполненный', () async {
    final state = await ready();
    final seq = state.activeStop!.seq;
    state.resolveStop(seq, success: false, reason: 'atm_down', note: 'Экран не отвечает');

    final stop = state.myRoute!.stops.firstWhere((s) => s.seq == seq);
    expect(stop.status, PointStatus.problem);
    expect(state.journal.first.reason, 'atm_down');
    expect(state.journal.first.note, 'Экран не отвечает');
  });

  test('После закрытия всех остановок маршрут получает статус completed', () async {
    final state = await ready();
    while (true) {
      final active = state.activeStop;
      if (active == null) break;
      state.resolveStop(active.seq, success: true);
    }
    final route = state.myRoute!;
    expect(route.status, 'completed');
    expect(route.stops.every((s) => s.status != PointStatus.pending), isTrue);
    // В заглушке 3 остановки уже закрыты и одна помечена проблемой, поэтому новых записей — 3.
    expect(state.journal.length, 3);
  });
}
