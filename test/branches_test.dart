import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cash_mobile/core/app_state.dart';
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

  test('Доставка проходит шаги new → accepted → in_transit → delivered → confirmed → completed', () async {
    final state = await ready();
    final branch = state.myBranches.firstWhere((b) => b.kind == 'delivery');
    expect(branch.status, 'new');
    for (final expected in ['accepted', 'in_transit', 'delivered', 'confirmed', 'completed']) {
      state.advanceBranch(branch.id);
      final current = state.myBranches.firstWhere((b) => b.id == branch.id);
      expect(current.status, expected);
    }
  });

  test('Приём идёт по своей цепочке и завершается на складе', () async {
    final state = await ready();
    final branch = state.myBranches.firstWhere((b) => b.kind == 'pickup');
    final start = branch.status;
    expect(start, 'in_progress');
    for (final expected in ['collected', 'handover', 'completed']) {
      state.advanceBranch(branch.id);
      expect(state.myBranches.firstWhere((b) => b.id == branch.id).status, expected);
    }
  });

  test('Каждый шаг пишется в аудит с пользователем', () async {
    final state = await ready();
    final branch = state.myBranches.firstWhere((b) => b.kind == 'delivery');
    state.advanceBranch(branch.id);
    expect(state.audit.first.action, 'branch.delivery.accepted');
    expect(state.audit.first.user, 'Кассир A');
  });

  test('Завершённый филиал дальше не двигается', () async {
    final state = await ready();
    final branch = state.myBranches.firstWhere((b) => b.kind == 'delivery');
    for (var i = 0; i < 8; i++) {
      state.advanceBranch(branch.id);
    }
    expect(state.myBranches.firstWhere((b) => b.id == branch.id).status, 'completed');
    expect(state.audit.length, 5);
  });
}
