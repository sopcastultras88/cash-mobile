import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

import 'models.dart';

/// Источник данных прототипа: сначала пробуем мок-сервер, затем локальная копия.
class Repository {
  Repository({this.baseUrl});

  /// Например http://127.0.0.1:8090 — если не задан, работаем только на локальной копии.
  final String? baseUrl;

  SeedData? _cache;
  bool usedRemote = false;

  bool get isRemote => usedRemote;

  Future<SeedData> load({bool forceRemote = false}) async {
    if (_cache != null && !forceRemote) return _cache!;
    if (baseUrl != null) {
      try {
        final res = await http
            .get(Uri.parse('$baseUrl/api/bootstrap'))
            .timeout(const Duration(milliseconds: 1500));
        if (res.statusCode == 200) {
          _cache = SeedData.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
          usedRemote = true;
          return _cache!;
        }
      } catch (_) {
        // молча уходим на локальную копию — для прототипа это штатный режим
      }
    }
    final raw = await rootBundle.loadString('assets/seed.json');
    _cache = SeedData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    usedRemote = false;
    return _cache!;
  }

  /// Отправка журнала действий на мок-сервер. При недоступности возвращает false —
  /// приложение остаётся в режиме «ожидает отправки» и повторит позже.
  Future<bool> pushSync(Map<String, dynamic> payload) async {
    if (baseUrl == null) return false;
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/sync'),
            headers: const {'content-type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 2));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Авторизация на моке. Пароли хранятся в заглушке, реальная проверка — забота бэкенда.
  Cashier? authenticate(SeedData data, String login, String password) {
    final norm = login.trim().toLowerCase();
    for (final u in data.users) {
      if (u.login.toLowerCase() == norm) {
        return password == 'demo' ? u : null;
      }
    }
    return null;
  }
}
