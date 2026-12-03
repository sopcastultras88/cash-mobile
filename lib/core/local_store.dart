import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Снимок локального состояния прототипа: то, что кассир сделал на устройстве.
/// Хранится в SharedPreferences, чтобы прогресс не терялся после перезапуска.
class LocalSnapshot {
  final Map<String, String> routeStatuses;
  final List<String> acceptedTerminals;
  final Map<String, String> branchStatuses;
  final Map<String, String> assignmentStatuses;
  final List<Map<String, dynamic>> journal;
  final bool pendingSync;

  const LocalSnapshot({
    this.routeStatuses = const {},
    this.acceptedTerminals = const [],
    this.branchStatuses = const {},
    this.assignmentStatuses = const {},
    this.journal = const [],
    this.pendingSync = false,
  });

  Map<String, dynamic> toJson() => {
        'routeStatuses': routeStatuses,
        'acceptedTerminals': acceptedTerminals,
        'branchStatuses': branchStatuses,
        'assignmentStatuses': assignmentStatuses,
        'journal': journal,
        'pendingSync': pendingSync,
      };

  factory LocalSnapshot.fromJson(Map<String, dynamic> j) => LocalSnapshot(
        routeStatuses: ((j['routeStatuses'] as Map?) ?? const {}).map((k, v) => MapEntry(k.toString(), v.toString())),
        acceptedTerminals: ((j['acceptedTerminals'] as List?) ?? const []).map((e) => e.toString()).toList(),
        branchStatuses: ((j['branchStatuses'] as Map?) ?? const {}).map((k, v) => MapEntry(k.toString(), v.toString())),
        assignmentStatuses: ((j['assignmentStatuses'] as Map?) ?? const {}).map((k, v) => MapEntry(k.toString(), v.toString())),
        journal: ((j['journal'] as List?) ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
        pendingSync: j['pendingSync'] as bool? ?? false,
      );
}

class LocalStore {
  static const _key = 'cash_mobile_snapshot_v1';

  Future<LocalSnapshot?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return LocalSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(LocalSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(snapshot.toJson()));
  }
}
