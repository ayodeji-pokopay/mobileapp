/// Shapes from `/api/v1/merchant/reports/transactions/*` (Insights &
/// Alerts API). Amounts are naira; rates are percentages; buckets are
/// already in Africa/Lagos time.
library;

double _d(Object? v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
int _i(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
double? _dn(Object? v) => v == null ? null : _d(v);

class PeriodSummary {
  const PeriodSummary({
    required this.total,
    required this.approved,
    required this.declined,
    required this.failed,
    required this.totalAmount,
    required this.approvedAmount,
    required this.approvedFees,
    required this.avgDurationMs,
    required this.approvalRate,
  });
  final int total;
  final int approved;
  final int declined;
  final int failed;
  final double totalAmount;
  final double approvedAmount;
  final double approvedFees;
  final double avgDurationMs;

  /// Percent, e.g. 83.33
  final double approvalRate;

  factory PeriodSummary.fromJson(Map<String, dynamic> j) => PeriodSummary(
    total: _i(j['total']),
    approved: _i(j['approved']),
    declined: _i(j['declined']),
    failed: _i(j['failed']),
    totalAmount: _d(j['totalAmount']),
    approvedAmount: _d(j['approvedAmount']),
    approvedFees: _d(j['approvedFees']),
    avgDurationMs: _d(j['avgDurationMs']),
    approvalRate: _d(j['approvalRate']),
  );
}

class SummaryComparison {
  const SummaryComparison({
    required this.current,
    required this.previous,
    this.countChangePct,
    this.approvedChangePct,
    this.approvedAmountChangePct,
  });
  final PeriodSummary current;
  final PeriodSummary? previous;

  /// null when the previous window has no data ("new").
  final double? countChangePct;
  final double? approvedChangePct;
  final double? approvedAmountChangePct;

  factory SummaryComparison.fromJson(Map<String, dynamic> j) =>
      SummaryComparison(
        current: PeriodSummary.fromJson(
          (j['current'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        previous: j['previous'] is Map
            ? PeriodSummary.fromJson((j['previous'] as Map).cast())
            : null,
        countChangePct: _dn(j['countChangePct']),
        approvedChangePct: _dn(j['approvedChangePct']),
        approvedAmountChangePct: _dn(j['approvedAmountChangePct']),
      );
}

class WeekdayBucket {
  const WeekdayBucket({
    required this.isoDayOfWeek,
    required this.count,
    required this.approved,
    required this.approvedAmount,
  });

  /// 1 = Monday … 7 = Sunday
  final int isoDayOfWeek;
  final int count;
  final int approved;
  final double approvedAmount;

  factory WeekdayBucket.fromJson(Map<String, dynamic> j) => WeekdayBucket(
    isoDayOfWeek: _i(j['isoDayOfWeek']),
    count: _i(j['count']),
    approved: _i(j['approved']),
    approvedAmount: _d(j['approvedAmount']),
  );
}

class HourBucket {
  const HourBucket({
    required this.hour,
    required this.count,
    required this.approved,
  });
  final int hour;
  final int count;
  final int approved;

  factory HourBucket.fromJson(Map<String, dynamic> j) => HourBucket(
    hour: _i(j['hour']),
    count: _i(j['count']),
    approved: _i(j['approved']),
  );
}

class TerminalBucket {
  const TerminalBucket({
    required this.tid,
    required this.count,
    required this.approved,
    required this.approvalRate,
    required this.approvedAmount,
  });
  final String tid;
  final int count;
  final int approved;
  final double approvalRate;
  final double approvedAmount;

  factory TerminalBucket.fromJson(Map<String, dynamic> j) => TerminalBucket(
    tid: j['tid']?.toString() ?? '',
    count: _i(j['count']),
    approved: _i(j['approved']),
    approvalRate: _d(j['approvalRate']),
    approvedAmount: _d(j['approvedAmount']),
  );
}

class DayPoint {
  const DayPoint({
    required this.date,
    required this.count,
    required this.approved,
    required this.approvedAmount,
  });
  final DateTime date;
  final int count;
  final int approved;
  final double approvedAmount;

  factory DayPoint.fromJson(Map<String, dynamic> j) => DayPoint(
    date: DateTime.tryParse(j['date']?.toString() ?? '') ?? DateTime(1970),
    count: _i(j['count']),
    approved: _i(j['approved']),
    approvedAmount: _d(j['approvedAmount']),
  );
}

/// One row of the `by-*` approval endpoints (by-scheme, by-bank,
/// by-entry-mode, by-online-offline). The backend sends every label, in a
/// fixed order, with `count: 0` for empty ones.
class ApprovalBucket {
  const ApprovalBucket({
    required this.label,
    required this.count,
    required this.approved,
    required this.approvalRate,
    required this.approvedAmount,
    this.avgDurationMs,
  });
  final String label;
  final int count;
  final int approved;

  /// Percent 0–100, two decimals, as sent.
  final double approvalRate;

  /// Naira.
  final double approvedAmount;
  final double? avgDurationMs;

  factory ApprovalBucket.fromJson(Map<String, dynamic> j) => ApprovalBucket(
    label: (j['label'] ?? '').toString().trim().toUpperCase(),
    count: _i(j['count']),
    approved: _i(j['approved']),
    approvalRate: _d(j['approvalRate']),
    approvedAmount: _d(j['approvedAmount']),
    avgDurationMs: _dn(j['avgDurationMs']),
  );
}

/// One row of `decline-reason-groups`. Merchants never get the raw codes.
class DeclineGroup {
  const DeclineGroup({
    required this.group,
    required this.count,
    this.examples = const [],
  });

  /// ISSUER, LIMIT, CARD, VELOCITY, FRAUD or OTHER.
  final String group;
  final int count;

  /// Response codes seen, most frequent first (admin only).
  final List<String> examples;

  factory DeclineGroup.fromJson(Map<String, dynamic> j) => DeclineGroup(
    group: (j['group'] ?? '').toString().trim().toUpperCase(),
    count: _i(j['count']),
    examples: [
      if (j['examples'] is List)
        for (final e in j['examples'] as List)
          if ('$e'.trim().isNotEmpty) '$e'.trim(),
    ],
  );
}

/// `fallback-rate` ({total, fallback, rate}) and `reversal-rate`
/// ({approved, reversed, rate}): a part of a whole, rate 0–100.
class RateStat {
  const RateStat({required this.part, required this.total, required this.rate});
  final int part;
  final int total;
  final double rate;

  factory RateStat.fallback(Map<String, dynamic> j) => RateStat(
    part: _i(j['fallback']),
    total: _i(j['total']),
    rate: _d(j['rate']),
  );

  factory RateStat.reversal(Map<String, dynamic> j) => RateStat(
    part: _i(j['reversed']),
    total: _i(j['approved']),
    rate: _d(j['rate']),
  );
}

/// `latency-percentiles`: switch round-trip times. The ms fields are null
/// when nothing was timed.
class LatencyStats {
  const LatencyStats({
    required this.count,
    this.p50Ms,
    this.p90Ms,
    this.p95Ms,
    this.p99Ms,
    this.maxMs,
  });
  final int count;
  final double? p50Ms;
  final double? p90Ms;
  final double? p95Ms;
  final double? p99Ms;
  final double? maxMs;

  factory LatencyStats.fromJson(Map<String, dynamic> j) => LatencyStats(
    count: _i(j['count']),
    p50Ms: _dn(j['p50Ms']),
    p90Ms: _dn(j['p90Ms']),
    p95Ms: _dn(j['p95Ms']),
    p99Ms: _dn(j['p99Ms']),
    maxMs: _dn(j['maxMs']),
  );
}

/// One row of `issuer-latency`, busiest banks first.
class IssuerLatency {
  const IssuerLatency({
    required this.bank,
    required this.count,
    this.p50Ms,
    this.p95Ms,
  });
  final String bank;
  final int count;
  final double? p50Ms;
  final double? p95Ms;

  factory IssuerLatency.fromJson(Map<String, dynamic> j) => IssuerLatency(
    bank: (j['bank'] ?? '').toString(),
    count: _i(j['count']),
    p50Ms: _dn(j['p50Ms']),
    p95Ms: _dn(j['p95Ms']),
  );
}

/// One card (first six + last four) declined repeatedly. Times are UTC.
class RepeatDecline {
  const RepeatDecline({
    required this.panMasked,
    required this.count,
    this.firstAt,
    this.lastAt,
    this.lastRc,
    this.lastRcDescription,
  });
  final String panMasked;
  final int count;
  final DateTime? firstAt;
  final DateTime? lastAt;
  final String? lastRc;
  final String? lastRcDescription;

  factory RepeatDecline.fromJson(Map<String, dynamic> j) => RepeatDecline(
    panMasked: (j['panMasked'] ?? '').toString(),
    count: _i(j['count']),
    firstAt: DateTime.tryParse('${j['firstAt'] ?? ''}'),
    lastAt: DateTime.tryParse('${j['lastAt'] ?? ''}'),
    lastRc: j['lastRc']?.toString(),
    lastRcDescription: j['lastRcDescription']?.toString(),
  );
}

List<T> parseList<T>(Object? data, T Function(Map<String, dynamic>) f) => [
  if (data is List)
    for (final e in data)
      if (e is Map) f(e.cast<String, dynamic>()),
];
