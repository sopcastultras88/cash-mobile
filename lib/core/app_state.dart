import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_store.dart';
import 'models.dart';
import 'repository.dart';

enum AppThemeKind { bs, alternative }

/// Запись аудита: кто и когда выполнил действие.
class AuditEntry {
  final String action;
  final String user;
  final DateTime at;
  const AuditEntry({required this.action, required this.user, required this.at});
}

/// Результат по остановке маршрута. Журнал уходит на сервер и хранится локально.
class StopResolution {
  final int seq;
  final String pointId;
  final bool success;
  final String? reason;
  final String? note;
  final String? photoPath;
  final DateTime at;
  const StopResolution({
    required this.seq,
    required this.pointId,
    required this.success,
    required this.at,
    this.reason,
    this.note,
    this.photoPath,
  });
}

class AppState extends ChangeNotifier {
  AppState(this.repository);

  final Repository repository;
  final LocalStore _localStore = LocalStore();

  Locale _locale = const Locale('ru');
  AppThemeKind _theme = AppThemeKind.bs;
  Cashier? _user;
  SeedData? _data;
  bool _loading = true;
  String? _error;
  bool _remote = false;
  bool _pendingSync = false;
  bool _syncing = false;
  bool _restored = false;

  final List<StopResolution> journal = [];
  final List<AuditEntry> audit = [];

  Locale get locale => _locale;
  AppThemeKind get theme => _theme;
  Cashier? get user => _user;
  SeedData? get data => _data;
  bool get loading => _loading;
  String? get error => _error;
  bool get isRemote => _remote;
  bool get pendingSync => _pendingSync;

  Brigade? get brigade {
    final u = _user;
    final d = _data;
    if (u == null || d == null) return null;
    for (final b in d.brigades) {
      if (b.id == u.brigadeId) return b;
    }
    return null;
  }

  /// Банкоматы своей бригады — по остановкам маршрута.
  List<AtmPoint> get myAtms {
    final d = _data;
    final b = brigade;
    if (d == null || b == null) return const [];
    final route = d.routeFor(b.id);
    if (route == null) return const [];
    final ids = route.stops.where((s) => s.type == PointType.atm).map((s) => s.pointId).toSet();
    return d.atms.where((a) => ids.contains(a.id)).toList();
  }

  /// Терминалы закреплены за бригадой заданиями: кассир видит только свои.
  List<TerminalPoint> get myTerminals {
    final d = _data;
    final b = brigade;
    if (d == null || b == null) return const [];
    return d.terminals.where((t) => t.brigadeId == b.id).toList();
  }

  /// Филиалы закреплены за бригадой заданиями на доставку или приём.
  List<BranchPoint> get myBranches {
    final d = _data;
    final b = brigade;
    if (d == null || b == null) return const [];
    return d.branches.where((x) => x.brigadeId == b.id).toList();
  }

  RoutePlan? get myRoute => _data?.routeFor(brigade?.id ?? '');

  /// Все маршруты бригады: у бригады может быть несколько, как в макете.
  List<RoutePlan> get myRoutes {
    final d = _data;
    final b = brigade;
    if (d == null || b == null) return const [];
    return d.routes.where((r) => r.brigadeId == b.id).toList();
  }

  RouteStop? get activeStop {
    final route = myRoute;
    if (route == null) return null;
    for (final s in route.stops) {
      if (s.status == PointStatus.active) return s;
    }
    return null;
  }

  int get acceptedTerminalsCount => myTerminals.where((t) => t.accepted).length;

  Assignment? get pendingAssignment {
    final d = _data;
    final b = brigade;
    if (d == null || b == null) return null;
    for (final a in d.assignments) {
      if (a.brigadeId == b.id && a.status == 'pending') return a;
    }
    return null;
  }

  BranchPoint? branchOf(String branchId) {
    final d = _data;
    if (d == null) return null;
    for (final b in d.branches) {
      if (b.id == branchId) return b;
    }
    return null;
  }

  static List<String> stepsFor(String kind) {
    if (kind == 'pickup') {
      return const ['new', 'in_progress', 'collected', 'handover', 'completed'];
    }
    return const ['new', 'accepted', 'in_transit', 'delivered', 'confirmed', 'completed'];
  }

  static String stepLabelKey(String status) {
    switch (status) {
      case 'accepted':
      case 'collected':
        return 'acceptFunds';
      case 'in_progress':
        return 'inWork';
      case 'in_transit':
        return 'inTransit';
      case 'delivered':
        return 'delivered';
      case 'confirmed':
        return 'handoverDone';
      case 'handover':
        return 'fundsHanded';
      case 'completed':
        return 'completedStatus';
      default:
        return 'newStatus';
    }
  }

  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString('locale');
    final savedTheme = prefs.getString('theme');
    if (savedLocale != null) _locale = Locale(savedLocale);
    if (savedTheme != null) {
      _theme = savedTheme == 'alternative' ? AppThemeKind.alternative : AppThemeKind.bs;
    }
    await refresh();
    await _restoreLocal();
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _data = await repository.load();
      _remote = repository.isRemote;
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> signIn(String login, String password) async {
    final d = _data ?? await repository.load();
    final found = repository.authenticate(d, login, password);
    if (found == null) return false;
    _user = found;
    notifyListeners();
    return true;
  }

  void signOut() {
    _user = null;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', locale.languageCode);
  }

  Future<void> setTheme(AppThemeKind kind) async {
    _theme = kind;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', kind == AppThemeKind.bs ? 'bs' : 'alternative');
  }

  /// Закрывает остановку: успех или проблема, затем активирует следующую ожидающую.
  void resolveStop(int seq, {required bool success, String? reason, String? note, String? photoPath}) {
    final data = _data;
    if (data == null) return;
    final route = myRoute;
    if (route == null) return;

    final updatedStops = <RouteStop>[];
    var activated = false;
    var closed = false;
    for (final s in route.stops) {
      if (s.seq == seq) {
        updatedStops.add(RouteStop(
          seq: s.seq,
          pointId: s.pointId,
          type: s.type,
          status: success ? PointStatus.done : PointStatus.problem,
        ));
        closed = true;
        continue;
      }
      if (closed && !activated && s.status == PointStatus.pending) {
        updatedStops.add(RouteStop(seq: s.seq, pointId: s.pointId, type: s.type, status: PointStatus.active));
        activated = true;
        continue;
      }
      updatedStops.add(s);
    }

    final allClosed = updatedStops.every((s) => s.status == PointStatus.done || s.status == PointStatus.problem);
    final updatedRoute = RoutePlan(
      id: route.id,
      brigadeId: route.brigadeId,
      name: route.name,
      status: allClosed ? 'completed' : route.status,
      stops: updatedStops,
    );

    final index = data.routes.indexWhere((r) => r.id == route.id);
    if (index >= 0) data.routes[index] = updatedRoute;

    journal.insert(
      0,
      StopResolution(
        seq: seq,
        pointId: route.stops.firstWhere((s) => s.seq == seq).pointId,
        success: success,
        reason: reason,
        note: note,
        photoPath: photoPath,
        at: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  /// Массовый приём терминалов своей бригады одной операцией.
  void acceptAllTerminals() {
    final data = _data;
    if (data == null) return;
    final mine = myTerminals.map((t) => t.id).toSet();
    var changed = 0;
    for (var i = 0; i < data.terminals.length; i++) {
      final t = data.terminals[i];
      if (mine.contains(t.id) && !t.accepted) {
        data.terminals[i] = TerminalPoint(
          id: t.id,
          address: t.address,
          accepted: true,
          brigadeId: t.brigadeId,
          pos: t.pos,
        );
        changed++;
      }
    }
    if (changed > 0) {
      audit.insert(0, AuditEntry(action: 'terminals.accept_all', user: _user?.name ?? '', at: DateTime.now()));
      _includeAcceptedTerminalsInRoute();
      notifyListeners();
    }
  }

  /// После массового приёма принятые терминалы попадают в маршрут бригады,
  /// если их там ещё нет: так выполняется требование «терминалы включаются в инкассацию».
  void _includeAcceptedTerminalsInRoute() {
    final data = _data;
    final route = myRoute;
    if (data == null || route == null) return;
    final existing = route.stops.map((s) => s.pointId).toSet();
    var seq = route.stops.isEmpty ? 0 : route.stops.map((s) => s.seq).reduce((a, b) => a > b ? a : b);
    var hasActive = route.stops.any((s) => s.status == PointStatus.active);
    final added = <RouteStop>[];
    for (final t in myTerminals) {
      if (!t.accepted || existing.contains(t.id)) continue;
      seq++;
      added.add(RouteStop(
        seq: seq,
        pointId: t.id,
        type: PointType.terminal,
        status: hasActive ? PointStatus.pending : PointStatus.active,
      ));
      hasActive = true;
      existing.add(t.id);
    }
    if (added.isEmpty) return;
    final ri = data.routes.indexWhere((r) => r.id == route.id);
    if (ri < 0) return;
    data.routes[ri] = RoutePlan(
      id: route.id,
      brigadeId: route.brigadeId,
      name: route.name,
      status: route.status,
      stops: [...route.stops, ...added],
    );
  }

  /// Переводит филиал на следующий шаг и пишет действие в аудит.
  void advanceBranch(String branchId) {
    final data = _data;
    if (data == null) return;
    final index = data.branches.indexWhere((b) => b.id == branchId);
    if (index < 0) return;
    final branch = data.branches[index];
    final steps = stepsFor(branch.kind);
    final current = steps.indexOf(branch.status);
    if (current < 0 || current >= steps.length - 1) return;
    final next = steps[current + 1];
    data.branches[index] = BranchPoint(
      id: branch.id,
      name: branch.name,
      kind: branch.kind,
      status: next,
      brigadeId: branch.brigadeId,
      amounts: branch.amounts,
      pos: branch.pos,
    );
    audit.insert(0, AuditEntry(
      action: 'branch.' + branch.kind + '.' + next,
      user: _user?.name ?? '',
      at: DateTime.now(),
    ));
    notifyListeners();
  }

  /// Принять назначение: филиал закрепляется за бригадой и попадает в маршрут.
  void acceptAssignment() {
    final d = _data;
    final b = brigade;
    final a = pendingAssignment;
    if (d == null || b == null || a == null) return;

    final ai = d.assignments.indexWhere((x) => x.id == a.id);
    if (ai < 0) return;
    d.assignments[ai] = Assignment(
      id: a.id,
      branchId: a.branchId,
      brigadeId: a.brigadeId,
      status: 'accepted',
      createdAt: a.createdAt,
      assignedBy: a.assignedBy,
      note: a.note,
    );

    final bi = d.branches.indexWhere((x) => x.id == a.branchId);
    if (bi >= 0) {
      final br = d.branches[bi];
      d.branches[bi] = BranchPoint(
        id: br.id,
        name: br.name,
        kind: br.kind,
        status: 'new',
        brigadeId: b.id,
        amounts: br.amounts,
        pos: br.pos,
      );
    }

    final route = myRoute;
    if (route != null) {
      var maxSeq = 0;
      var hasActive = false;
      for (final s in route.stops) {
        if (s.seq > maxSeq) maxSeq = s.seq;
        if (s.status == PointStatus.active) hasActive = true;
      }
      final stops = List<RouteStop>.from(route.stops)
        ..add(RouteStop(
          seq: maxSeq + 1,
          pointId: a.branchId,
          type: PointType.branch,
          status: hasActive ? PointStatus.pending : PointStatus.active,
        ));
      final ri = d.routes.indexWhere((x) => x.id == route.id);
      if (ri >= 0) {
        d.routes[ri] = RoutePlan(
          id: route.id,
          brigadeId: route.brigadeId,
          name: route.name,
          status: route.status,
          stops: stops,
        );
      }
    }

    audit.insert(0, AuditEntry(action: 'assignment.accepted', user: _user?.name ?? '', at: DateTime.now()));
    notifyListeners();
  }

  /// Отклонить назначение: причина обязательна, она попадает в аудит.
  void rejectAssignment(String reason, {String? note}) {
    final d = _data;
    final a = pendingAssignment;
    if (d == null || a == null) return;

    final ai = d.assignments.indexWhere((x) => x.id == a.id);
    if (ai < 0) return;
    d.assignments[ai] = Assignment(
      id: a.id,
      branchId: a.branchId,
      brigadeId: a.brigadeId,
      status: 'rejected',
      createdAt: a.createdAt,
      assignedBy: a.assignedBy,
      note: a.note,
    );

    audit.insert(0, AuditEntry(
      action: 'assignment.rejected:' + reason + (note == null ? '' : ':' + note),
      user: _user?.name ?? '',
      at: DateTime.now(),
    ));
    notifyListeners();
  }

  // --- Локальное состояние и офлайн-очередь ---

  @override
  void notifyListeners() {
    super.notifyListeners();
    if (!_restored) return;
    Future<void>.delayed(const Duration(milliseconds: 250), _persist);
  }

  LocalSnapshot _snapshot() {
    final data = _data;
    final statuses = <String, String>{};
    final branchStatuses = <String, String>{};
    final assignmentStatuses = <String, String>{};
    if (data != null) {
      for (final r in data.routes) {
        for (final s in r.stops) {
          statuses[r.id + '#' + s.seq.toString()] = s.status.name;
        }
      }
      for (final b in data.branches) {
        branchStatuses[b.id] = b.status;
      }
      for (final a in data.assignments) {
        assignmentStatuses[a.id] = a.status;
      }
    }
    return LocalSnapshot(
      routeStatuses: statuses,
      acceptedTerminals: myTerminals.where((t) => t.accepted).map((t) => t.id).toList(),
      branchStatuses: branchStatuses,
      assignmentStatuses: assignmentStatuses,
      journal: journal
          .map((j) => {
                'seq': j.seq,
                'pointId': j.pointId,
                'success': j.success,
                'reason': j.reason,
                'note': j.note,
                'photoPath': j.photoPath,
                'at': j.at.toIso8601String(),
              })
          .toList(),
      pendingSync: _pendingSync,
    );
  }

  Future<void> _persist() async {
    final data = _data;
    if (data == null || _user == null) return;
    final snap = _snapshot();
    await _localStore.save(snap);
    await _trySync(snap);
  }

  Future<void> _trySync(LocalSnapshot snap) async {
    if (_syncing) return;
    _syncing = true;
    final ok = await repository.pushSync({
      'user': _user?.name ?? '',
      'journal': snap.journal,
      'routeStatuses': snap.routeStatuses,
      'terminalsAccepted': snap.acceptedTerminals,
      'branchStatuses': snap.branchStatuses,
      'assignmentStatuses': snap.assignmentStatuses,
    });
    _syncing = false;
    final pending = !ok;
    if (pending != _pendingSync) {
      _pendingSync = pending;
      super.notifyListeners();
    }
  }

  /// Ручная попытка отправить накопленное.
  Future<void> flushPending() async {
    await _persist();
    if (!_pendingSync) return;
    await _trySync(_snapshot());
  }

  Future<void> _restoreLocal() async {
    _restored = true;
    final snap = await _localStore.load();
    if (snap == null) return;
    _pendingSync = snap.pendingSync;
    final data = _data;
    if (data == null) return;

    for (var i = 0; i < data.routes.length; i++) {
      final r = data.routes[i];
      var changed = false;
      final stops = <RouteStop>[];
      for (final s in r.stops) {
        final raw = snap.routeStatuses[r.id + '#' + s.seq.toString()];
        if (raw == null) {
          stops.add(s);
          continue;
        }
        final status = PointStatus.values.firstWhere((v) => v.name == raw, orElse: () => s.status);
        if (status != s.status) changed = true;
        stops.add(RouteStop(seq: s.seq, pointId: s.pointId, type: s.type, status: status));
      }
      if (changed) {
        data.routes[i] = RoutePlan(
          id: r.id,
          brigadeId: r.brigadeId,
          name: r.name,
          status: r.status,
          stops: stops,
        );
      }
    }

    for (var i = 0; i < data.terminals.length; i++) {
      final t = data.terminals[i];
      if (snap.acceptedTerminals.contains(t.id) && !t.accepted) {
        data.terminals[i] = TerminalPoint(
          id: t.id,
          address: t.address,
          accepted: true,
          brigadeId: t.brigadeId,
          pos: t.pos,
        );
      }
    }

    for (var i = 0; i < data.branches.length; i++) {
      final b = data.branches[i];
      final raw = snap.branchStatuses[b.id];
      if (raw != null && raw != b.status) {
        data.branches[i] = BranchPoint(
          id: b.id,
          name: b.name,
          kind: b.kind,
          status: raw,
          brigadeId: b.brigadeId,
          amounts: b.amounts,
          pos: b.pos,
        );
      }
    }

    for (var i = 0; i < data.assignments.length; i++) {
      final a = data.assignments[i];
      final raw = snap.assignmentStatuses[a.id];
      if (raw != null && raw != a.status) {
        data.assignments[i] = Assignment(
          id: a.id,
          branchId: a.branchId,
          brigadeId: a.brigadeId,
          status: raw,
          createdAt: a.createdAt,
          assignedBy: a.assignedBy,
          note: a.note,
        );
      }
    }

    for (final raw in snap.journal) {
      journal.add(StopResolution(
        seq: raw['seq'] as int,
        pointId: raw['pointId'] as String,
        success: raw['success'] as bool,
        reason: raw['reason'] as String?,
        note: raw['note'] as String?,
        photoPath: raw['photoPath'] as String?,
        at: DateTime.tryParse(raw['at'] as String? ?? '') ?? DateTime.now(),
      ));
    }
  }

  /// Статус точки по идентификатору: берётся из остановки маршрута или из справочника.
  PointStatus statusOf(String pointId) {
    final route = myRoute;
    if (route != null) {
      for (final s in route.stops) {
        if (s.pointId == pointId) return s.status;
      }
    }
    final d = _data;
    if (d != null) {
      for (final a in d.atms) {
        if (a.id == pointId) return a.status;
      }
    }
    return PointStatus.pending;
  }

  /// Применяет результат по точке: закрывает остановку маршрута с той же точкой.
  Future<void> applyResult({
    required String pointId,
    required PointStatus status,
    String? reason,
    String? note,
    String? photoPath,
  }) async {
    final route = myRoute;
    if (route == null) return;
    for (final s in route.stops) {
      if (s.pointId == pointId) {
        resolveStop(
          s.seq,
          success: status != PointStatus.problem,
          reason: reason,
          note: note,
          photoPath: photoPath,
        );
        return;
      }
    }
  }
}
