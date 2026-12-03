import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cash_mobile/core/app_state.dart';
import 'package:cash_mobile/core/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> ready(String login) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(Repository());
    await state.bootstrap();
    await state.signIn(login, 'demo');
    return state;
  }

  test('Бригада 1 видит 90 терминалов, до приёма ни один не принят', () async {
    final state = await ready('cashier.a');
    expect(state.myTerminals.length, 90);
    expect(state.acceptedTerminalsCount, 0);
  });

  test('Массовый приём закрывает все 90 и пишет аудит с пользователем и временем', () async {
    final state = await ready('cashier.a');
    state.acceptAllTerminals();

    expect(state.acceptedTerminalsCount, 90);
    expect(state.audit.length, 1);
    expect(state.audit.first.action, 'terminals.accept_all');
    expect(state.audit.first.user, 'Кассир A');
    expect(DateTime.now().difference(state.audit.first.at).inMinutes, lessThanOrEqualTo(1));
  });

  test('Повторный приём не создаёт второй записи аудита', () async {
    final state = await ready('cashier.a');
    state.acceptAllTerminals();
    state.acceptAllTerminals();
    expect(state.audit.length, 1);
    expect(state.acceptedTerminalsCount, 90);
  });

  test('Бригада 2 видит только свои 12 терминалов', () async {
    final state = await ready('cashier.b');
    expect(state.myTerminals.length, 12);
    expect(state.myTerminals.every((t) => t.id.startsWith('M152')), isTrue);
  });
}
