import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:cash_mobile/core/app_state.dart';
import 'package:cash_mobile/core/models.dart';
import 'package:cash_mobile/core/repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Снимок состояния накладывается на данные после запуска', () async {
    final snapshot = {
      'routeStatuses': {'rt-1#7': 'done', 'rt-1#4': 'done'},
      'acceptedTerminals': ['M1510001', 'M1510002'],
      'branchStatuses': {'brch-3': 'completed'},
      'assignmentStatuses': {'asg-1': 'rejected'},
      'journal': [
        {
          'seq': 4,
          'pointId': 'A0100004',
          'success': true,
          'reason': null,
          'note': 'офлайн-запись',
          'photoPath': null,
          'at': '2026-12-03T19:00:00.000',
        }
      ],
      'pendingSync': true,
    };
    SharedPreferences.setMockInitialValues({'cash_mobile_snapshot_v1': jsonEncode(snapshot)});

    final state = AppState(Repository());
    await state.bootstrap();
    await state.signIn('cashier.a', 'demo');

    final stop = state.myRoute!.stops.firstWhere((s) => s.seq == 7);
    expect(stop.status, PointStatus.done);
    expect(state.acceptedTerminalsCount, greaterThanOrEqualTo(2));
    expect(state.pendingSync, isTrue);
    expect(state.journal.any((j) => j.note == 'офлайн-запись'), isTrue);
  });

  test('Без снимка приложение стартует на чистых заглушках', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(Repository());
    await state.bootstrap();
    await state.signIn('cashier.a', 'demo');

    expect(state.pendingSync, isFalse);
    expect(state.journal, isEmpty);
    expect(state.acceptedTerminalsCount, 0);
  });

  test('Действие сохраняется в локальный снимок', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(Repository());
    await state.bootstrap();
    await state.signIn('cashier.a', 'demo');

    final seq = state.activeStop!.seq;
    state.resolveStop(seq, success: true);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('cash_mobile_snapshot_v1');
    expect(raw, isNotNull);
    expect(raw!.contains('routeStatuses'), isTrue);
  });
}
