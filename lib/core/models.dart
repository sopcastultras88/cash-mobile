class Brigade {
  final String id;
  final String name;
  final String vehicle;
  final String foreman;
  final String driver;
  const Brigade({required this.id, required this.name, required this.vehicle, required this.foreman, required this.driver});

  factory Brigade.fromJson(Map<String, dynamic> j) => Brigade(
        id: j['id'] as String,
        name: j['name'] as String,
        vehicle: j['vehicle'] as String? ?? '',
        foreman: j['foreman'] as String? ?? '',
        driver: j['driver'] as String? ?? '',
      );
}

class Cashier {
  final String id;
  final String login;
  final String name;
  final String brigadeId;
  const Cashier({required this.id, required this.login, required this.name, required this.brigadeId});

  factory Cashier.fromJson(Map<String, dynamic> j) => Cashier(
        id: j['id'] as String,
        login: j['login'] as String,
        name: j['name'] as String,
        brigadeId: j['brigadeId'] as String,
      );
}

enum PointType { atm, terminal, branch }

PointType pointTypeFrom(String raw) {
  switch (raw) {
    case 'terminal':
      return PointType.terminal;
    case 'branch':
      return PointType.branch;
    default:
      return PointType.atm;
  }
}

/// Географическая точка: широта и долгота в градусах.
class GeoPos {
  final double lat;
  final double lon;
  const GeoPos(this.lat, this.lon);
  factory GeoPos.fromJson(Map<String, dynamic> j) =>
      GeoPos((j['lat'] as num).toDouble(), (j['lon'] as num).toDouble());
}

class MoneyLine {
  final int nominal;
  final int count;
  const MoneyLine(this.nominal, this.count);
  factory MoneyLine.fromJson(Map<String, dynamic> j) => MoneyLine(j['nominal'] as int, j['count'] as int);
  int get total => nominal * count;
}

class MoneyStack {
  final String currency;
  final List<MoneyLine> lines;
  final int total;
  const MoneyStack({required this.currency, required this.lines, required this.total});
  factory MoneyStack.fromJson(Map<String, dynamic> j) => MoneyStack(
        currency: j['currency'] as String,
        lines: (j['lines'] as List).map((e) => MoneyLine.fromJson(e as Map<String, dynamic>)).toList(),
        total: j['total'] as int,
      );
}

enum PointStatus { pending, active, done, problem }

PointStatus pointStatusFrom(String raw) {
  switch (raw) {
    case 'active':
      return PointStatus.active;
    case 'done':
      return PointStatus.done;
    case 'problem':
      return PointStatus.problem;
    default:
      return PointStatus.pending;
  }
}

class AtmPoint {
  final String id;
  final String address;
  final PointStatus status;
  final GeoPos pos;
  final int orderAmount;
  final String currency;
  final String planned;
  const AtmPoint({required this.id, required this.address, required this.status, required this.pos,
      required this.orderAmount, required this.currency, required this.planned});

  factory AtmPoint.fromJson(Map<String, dynamic> j) {
    final order = (j['order'] as Map<String, dynamic>?) ?? const {};
    return AtmPoint(
      id: j['id'] as String,
      address: j['address'] as String,
      status: pointStatusFrom(j['status'] as String? ?? 'pending'),
      pos: GeoPos.fromJson(j['pos'] as Map<String, dynamic>),
      orderAmount: (order['amount'] as int?) ?? 0,
      currency: (order['currency'] as String?) ?? 'AZN',
      planned: (order['planned'] as String?) ?? '',
    );
  }
}

class TerminalPoint {
  final String id;
  final String address;
  final bool accepted;
  final String brigadeId;
  final GeoPos pos;
  const TerminalPoint({
    required this.id,
    required this.address,
    required this.accepted,
    required this.pos,
    this.brigadeId = '',
  });
  factory TerminalPoint.fromJson(Map<String, dynamic> j) => TerminalPoint(
        id: j['id'] as String,
        address: j['address'] as String,
        accepted: j['accepted'] as bool? ?? false,
        brigadeId: j['brigadeId'] as String? ?? '',
        pos: GeoPos.fromJson(j['pos'] as Map<String, dynamic>),
      );
}

class BranchPoint {
  final String id;
  final String name;
  final String kind;
  final String status;
  final String brigadeId;
  final List<MoneyStack> amounts;
  final GeoPos pos;
  const BranchPoint({
    required this.id,
    required this.name,
    required this.kind,
    required this.status,
    required this.amounts,
    required this.pos,
    this.brigadeId = '',
  });

  factory BranchPoint.fromJson(Map<String, dynamic> j) => BranchPoint(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: j['kind'] as String,
        status: j['status'] as String? ?? 'new',
        brigadeId: j['brigadeId'] as String? ?? '',
        amounts: (j['amounts'] as List).map((e) => MoneyStack.fromJson(e as Map<String, dynamic>)).toList(),
        pos: GeoPos.fromJson(j['pos'] as Map<String, dynamic>),
      );
}

class RouteStop {
  final int seq;
  final String pointId;
  final PointType type;
  final PointStatus status;
  const RouteStop({required this.seq, required this.pointId, required this.type, required this.status});
  factory RouteStop.fromJson(Map<String, dynamic> j) => RouteStop(
        seq: j['seq'] as int,
        pointId: j['pointId'] as String,
        type: pointTypeFrom(j['type'] as String),
        status: pointStatusFrom(j['status'] as String? ?? 'pending'),
      );
}

class RoutePlan {
  final String id;
  final String brigadeId;
  final String name;
  final String status;
  final List<RouteStop> stops;
  const RoutePlan({required this.id, required this.brigadeId, required this.name, required this.status, required this.stops});
  factory RoutePlan.fromJson(Map<String, dynamic> j) => RoutePlan(
        id: j['id'] as String,
        brigadeId: j['brigadeId'] as String,
        name: j['name'] as String,
        status: j['status'] as String? ?? 'planned',
        stops: (j['stops'] as List).map((e) => RouteStop.fromJson(e as Map<String, dynamic>)).toList(),
      );
}

class SeedData {
  final List<Brigade> brigades;
  final List<Cashier> users;
  final List<AtmPoint> atms;
  final List<TerminalPoint> terminals;
  final List<BranchPoint> branches;
  final List<RoutePlan> routes;
  final List<Assignment> assignments;
  const SeedData({required this.brigades, required this.users, required this.atms,
      required this.terminals, required this.branches, required this.routes,
      this.assignments = const []});

  factory SeedData.fromJson(Map<String, dynamic> j) => SeedData(
        brigades: (j['brigades'] as List).map((e) => Brigade.fromJson(e as Map<String, dynamic>)).toList(),
        users: (j['users'] as List).map((e) => Cashier.fromJson(e as Map<String, dynamic>)).toList(),
        atms: (j['atms'] as List).map((e) => AtmPoint.fromJson(e as Map<String, dynamic>)).toList(),
        terminals: (j['terminals'] as List).map((e) => TerminalPoint.fromJson(e as Map<String, dynamic>)).toList(),
        branches: (j['branches'] as List).map((e) => BranchPoint.fromJson(e as Map<String, dynamic>)).toList(),
        routes: (j['routes'] as List).map((e) => RoutePlan.fromJson(e as Map<String, dynamic>)).toList(),
        assignments: ((j['assignments'] as List?) ?? const [])
            .map((e) => Assignment.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Brigade brigadeOf(String id) => brigades.firstWhere((b) => b.id == id);
  RoutePlan? routeFor(String brigadeId) {
    for (final r in routes) {
      if (r.brigadeId == brigadeId) return r;
    }
    return null;
  }
}

/// Назначение филиала бригаде администратором: приходит push-сообщением.
class Assignment {
  final String id;
  final String branchId;
  final String brigadeId;
  final String status;
  final String createdAt;
  final String assignedBy;
  final String note;
  const Assignment({
    required this.id,
    required this.branchId,
    required this.brigadeId,
    required this.status,
    required this.createdAt,
    required this.assignedBy,
    required this.note,
  });

  factory Assignment.fromJson(Map<String, dynamic> j) => Assignment(
        id: j['id'] as String,
        branchId: j['branchId'] as String,
        brigadeId: j['brigadeId'] as String,
        status: j['status'] as String? ?? 'pending',
        createdAt: j['createdAt'] as String? ?? '',
        assignedBy: j['assignedBy'] as String? ?? '',
        note: j['note'] as String? ?? '',
      );
}
