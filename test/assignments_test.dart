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

  test('Кассир видит новое назначение филиала', () async {
    final state = await ready('cashier.a');
    final a = state.pendingAssignment;
    expect(a, isNotNull);
    expect(a!.branchId, 'brch-4');
    expect(state.branchOf('brch-4')!.name, 'Филиал Гянджлик');
  });

  test('Принятие закрепляет филиал за бригадой и добавляет остановку', () async {
    final state = await ready('cashier.a');
    final before = state.myRoute!.stops.length;
    state.acceptAssignment();

    expect(state.pendingAssignment, isNull);
    expect(state.myBranches.any((b) => b.id == 'brch-4'), isTrue);
    expect(state.myRoute!.stops.length, before + 1);
    expect(state.myRoute!.stops.last.pointId, 'brch-4');
    expect(state.audit.first.action, 'assignment.accepted');
  });

  test('Отказ требует причину и пишет её в аудит', () async {
    final state = await ready('cashier.a');
    state.rejectAssignment('no_time', note: 'Бригада в другом районе');

    expect(state.pendingAssignment, isNull);
    expect(state.audit.first.action, contains('assignment.rejected'));
    expect(state.audit.first.action, contains('no_time'));
    expect(state.audit.first.action, contains('Бригада в другом районе'));
    expect(state.myBranches.any((b) => b.id == 'brch-4'), isFalse);
  });

  test('Вторая бригада не видит чужое назначение', () async {
    final state = await ready('cashier.b');
    expect(state.pendingAssignment, isNull);
  });
}
