/// Pure helpers behind the Sales overview: terminal filters, merging
/// per-terminal reports, chart buckets, busy times, and the card layout
/// the merchant can customise. No Flutter imports, so it is unit-testable.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../core/api/models/merchant_models.dart';
import '../../core/api/models/transaction_models.dart';

// ── Terminal filter ─────────────────────────────────────────────────────

/// Stable key for a set of terminal ids: sorted and comma-joined, or null
/// when nothing is selected (meaning "all terminals").
String? tidsKey(Iterable<String> tids) {
  final list = tids.where((t) => t.isNotEmpty).toSet().toList()..sort();
  return list.isEmpty ? null : list.join(',');
}

List<String> tidsFromKey(String? key) =>
    key == null || key.isEmpty ? const [] : key.split(',');

// ── Merging per-terminal sales reports ──────────────────────────────────

num _sum(Iterable<num?> xs) => xs.fold<num>(0, (a, v) => a + (v ?? 0));

/// One report covering several terminals, built from one report per
/// terminal. Amounts and counts add up; breakdown rows with the same key
/// are combined. Merchant-wide fields (settlement totals, names) come from
/// the first report, since the backend does not split them by terminal.
MerchantSalesReportResponse mergeSalesReports(
  List<MerchantSalesReportResponse> reports,
) {
  if (reports.isEmpty) return const MerchantSalesReportResponse();
  if (reports.length == 1) return reports.first;
  final first = reports.first;

  final schemes = <String, CardSchemeSummary>{};
  for (final c in reports.expand((r) => r.cardSchemeBreakdown)) {
    final k = (c.cardScheme ?? '').toUpperCase();
    final prev = schemes[k];
    schemes[k] = prev == null
        ? c.copyWith(totalAmount: c.amount, totalSales: null)
        : prev.copyWith(
            transactionCount:
                (prev.transactionCount ?? 0) + (c.transactionCount ?? 0),
            totalAmount: (prev.amount ?? 0) + (c.amount ?? 0),
            totalFees: (prev.feeAmount ?? 0) + (c.feeAmount ?? 0),
            fees: null,
            netAmount: (prev.netAmount ?? 0) + (c.netAmount ?? 0),
            averageTransactionValue: null,
          );
  }

  final channels = <String, ChannelSummary>{};
  for (final c in reports.expand((r) => r.channelBreakdown)) {
    final k = (c.channel ?? '').toUpperCase();
    final prev = channels[k];
    channels[k] = prev == null
        ? c
        : prev.copyWith(
            totalAmount: (prev.totalAmount ?? 0) + (c.totalAmount ?? 0),
            transactionCount:
                (prev.transactionCount ?? 0) + (c.transactionCount ?? 0),
          );
  }

  final terminals = <String, TerminalSummary>{};
  for (final t in reports.expand((r) => r.terminalBreakdown)) {
    final k = t.tid ?? '';
    final prev = terminals[k];
    terminals[k] = prev == null
        ? t
        : prev.copyWith(
            totalSales: (prev.totalSales ?? 0) + (t.totalSales ?? 0),
            transactionCount:
                (prev.transactionCount ?? 0) + (t.transactionCount ?? 0),
            fees: (prev.fees ?? 0) + (t.fees ?? 0),
          );
  }

  final days = <String, DailyBreakdown>{};
  for (final d in reports.expand((r) => r.dailyBreakdown)) {
    final k = d.date ?? '';
    final prev = days[k];
    days[k] = prev == null
        ? d
        : prev.copyWith(
            transactionCount:
                (prev.transactionCount ?? 0) + (d.transactionCount ?? 0),
            totalAmount: (prev.totalAmount ?? 0) + (d.totalAmount ?? 0),
            totalFees: (prev.totalFees ?? 0) + (d.totalFees ?? 0),
            netAmount: (prev.netAmount ?? 0) + (d.netAmount ?? 0),
          );
  }

  CountAmount? countAmount(
    CountAmount? Function(MerchantSalesReportResponse) f,
  ) {
    final xs = reports.map(f).whereType<CountAmount>().toList();
    if (xs.isEmpty) return null;
    return CountAmount(
      count: _sum(xs.map((x) => x.count)).toInt(),
      amount: _sum(xs.map((x) => x.amount)),
    );
  }

  final prevs = reports.map((r) => r.previousPeriod).whereType<PeriodTotals>();
  final previous = prevs.length != reports.length
      ? null
      : PeriodTotals(
          startDate: prevs.first.startDate,
          endDate: prevs.first.endDate,
          totalSales: _sum(prevs.map((p) => p.totalSales)),
          totalTransactionCount: _sum(
            prevs.map((p) => p.totalTransactionCount),
          ).toInt(),
          totalFees: _sum(prevs.map((p) => p.totalFees)),
          netAmount: _sum(prevs.map((p) => p.netAmount)),
        );

  return first.copyWith(
    totalSales: _sum(reports.map((r) => r.totalSales)),
    totalTransactionCount: _sum(
      reports.map((r) => r.totalTransactionCount),
    ).toInt(),
    totalFees: _sum(reports.map((r) => r.totalFees)),
    netAmount: _sum(reports.map((r) => r.netAmount)),
    cardSchemeBreakdown: schemes.values.toList(),
    channelBreakdown: channels.values.toList(),
    terminalBreakdown: terminals.values.toList(),
    dailyBreakdown: (days.values.toList()
      ..sort((a, b) => (a.date ?? '').compareTo(b.date ?? ''))),
    refunds: countAmount((r) => r.refunds),
    chargebacks: countAmount((r) => r.chargebacks),
    previousPeriod: previous,
  );
}

// ── Period windows and chart buckets ────────────────────────────────────

/// A picked date range as a period code, `CUSTOM:2026-11-01:2026-11-10`,
/// so everything keyed on the period (providers, caches, charts) treats
/// it like the presets.
String customSalesPeriod(DateTime start, DateTime end) {
  String ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final (a, b) = end.isBefore(start) ? (end, start) : (start, end);
  return 'CUSTOM:${ymd(a)}:${ymd(b)}';
}

/// Start and end days of a [customSalesPeriod] code; null for presets or
/// anything unreadable.
({DateTime start, DateTime end})? parseCustomPeriod(String period) {
  final parts = period.split(':');
  if (parts.length != 3 || parts[0] != 'CUSTOM') return null;
  final a = DateTime.tryParse(parts[1]);
  final b = DateTime.tryParse(parts[2]);
  if (a == null || b == null || b.isBefore(a)) return null;
  return (
    start: DateTime(a.year, a.month, a.day),
    end: DateTime(b.year, b.month, b.day),
  );
}

/// Days covered by a sales period code, both ends included.
int salesPeriodDays(String period) {
  final c = parseCustomPeriod(period);
  if (c != null) return _calendarDays(c.start, c.end) + 1;
  return switch (period) {
    'DAILY' => 1,
    'WEEKLY' => 7,
    'MONTHLY' => 30,
    'YEARLY' => 365,
    _ => 7,
  };
}

/// Midnight [n] calendar days from [d]. Unlike adding a Duration, this
/// stays on midnight across a daylight-saving change.
DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// The current window (ending today) and the same-length window before it.
class SalesWindow {
  const SalesWindow({
    required this.period,
    required this.start,
    required this.end,
    required this.previousStart,
    required this.previousEnd,
  });

  final String period;

  /// Midnight of the first day of the current window.
  final DateTime start;
  final DateTime end;

  /// Midnight of the first day of the previous window.
  final DateTime previousStart;

  /// Last day of the previous window (the day before [start]).
  final DateTime previousEnd;

  int get days => salesPeriodDays(period);

  factory SalesWindow.of(String period, DateTime now) {
    final days = salesPeriodDays(period);
    final today = DateTime(now.year, now.month, now.day);
    final custom = parseCustomPeriod(period);
    if (custom != null) {
      // A range ending today runs to now; an older one to the end of its
      // last day. The comparison is the same number of days just before.
      final endsToday = !custom.end.isBefore(today);
      return SalesWindow(
        period: period,
        start: custom.start,
        end: endsToday
            ? now
            : DateTime(
                custom.end.year,
                custom.end.month,
                custom.end.day,
                23,
                59,
                59,
              ),
        previousStart: _addDays(custom.start, -days),
        previousEnd: _addDays(custom.start, -1),
      );
    }
    final start = _addDays(today, -(days - 1));
    return SalesWindow(
      period: period,
      start: start,
      end: now,
      previousStart: _addDays(start, -days),
      previousEnd: _addDays(start, -1),
    );
  }
}

/// Unit of one bar on the gross sales chart.
enum BucketUnit { hour, day, month }

/// Custom ranges: hours for one day, a bar per day up to three months,
/// twelve bars beyond that.
BucketUnit bucketUnit(String period) {
  if (parseCustomPeriod(period) != null) {
    final days = salesPeriodDays(period);
    return days == 1
        ? BucketUnit.hour
        : days > 92
        ? BucketUnit.month
        : BucketUnit.day;
  }
  return switch (period) {
    'DAILY' => BucketUnit.hour,
    'YEARLY' => BucketUnit.month,
    _ => BucketUnit.day,
  };
}

/// Bars on the gross sales chart: 24 hours for a day, one per day for a
/// week or month, 12 for a year.
int bucketCount(String period) => switch (bucketUnit(period)) {
  BucketUnit.hour => 24,
  BucketUnit.month => 12,
  BucketUnit.day => salesPeriodDays(period),
};

int _calendarDays(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// Which bar [local] falls in for a window starting at [windowStart], or
/// null when it is outside the window.
int? bucketIndex(DateTime local, DateTime windowStart, String period) {
  final day = _calendarDays(windowStart, local);
  final days = salesPeriodDays(period);
  if (day < 0 || day >= days) return null;
  return switch (bucketUnit(period)) {
    BucketUnit.hour => local.hour,
    BucketUnit.day => day,
    BucketUnit.month => math.min(11, day * 12 ~/ days),
  };
}

/// The first moment covered by bar [i] of a window starting at
/// [windowStart]; used for axis labels.
DateTime bucketStart(int i, DateTime windowStart, String period) =>
    switch (bucketUnit(period)) {
      BucketUnit.hour => windowStart.add(Duration(hours: i)),
      BucketUnit.day => windowStart.add(Duration(days: i)),
      BucketUnit.month => windowStart.add(
        Duration(days: (i * salesPeriodDays(period) / 12).ceil()),
      ),
    };

bool isApproved(TransactionResponse t) =>
    (t.status ?? '').toUpperCase() == 'APPROVED';

DateTime? localTime(TransactionResponse t) =>
    DateTime.tryParse(t.transactionDate ?? '')?.toLocal();

/// Approved sales per bar for a window starting at [windowStart].
List<double> bucketTotals(
  Iterable<TransactionResponse> txns,
  DateTime windowStart,
  String period,
) {
  final out = List<double>.filled(bucketCount(period), 0);
  for (final t in txns) {
    if (!isApproved(t)) continue;
    final d = localTime(t);
    if (d == null) continue;
    final i = bucketIndex(d, windowStart, period);
    if (i != null) out[i] += (t.amount ?? 0).toDouble();
  }
  return out;
}

/// [bucketTotals] split by terminal id.
Map<String, List<double>> bucketTotalsByTid(
  Iterable<TransactionResponse> txns,
  DateTime windowStart,
  String period,
) {
  final byTid = <String, List<TransactionResponse>>{};
  for (final t in txns) {
    byTid.putIfAbsent(t.tid ?? '', () => []).add(t);
  }
  return {
    for (final e in byTid.entries)
      e.key: bucketTotals(e.value, windowStart, period),
  };
}

/// The [n] most recent transactions, newest first.
List<TransactionResponse> latestTransactions(
  Iterable<TransactionResponse> txns,
  int n,
) {
  final sorted = [...txns]
    ..sort(
      (a, b) => (b.transactionDate ?? '').compareTo(a.transactionDate ?? ''),
    );
  return sorted.take(n).toList();
}

// ── Busy times ──────────────────────────────────────────────────────────

/// Average approved sales per hour of day or per weekday, for the current
/// and previous windows. [peak] is the busiest slot of the current window,
/// or null when nothing sold.
class BusyTimes {
  const BusyTimes({
    required this.current,
    required this.previous,
    required this.peak,
  });
  final List<double> current;
  final List<double> previous;
  final int? peak;

  bool get isEmpty => peak == null;
}

int? _peak(List<double> xs) {
  var best = -1;
  for (var i = 0; i < xs.length; i++) {
    if (xs[i] > 0 && (best < 0 || xs[i] > xs[best])) best = i;
  }
  return best < 0 ? null : best;
}

List<double> _byWeekday(
  Iterable<TransactionResponse> txns,
  DateTime start,
  int days,
) {
  final sums = List<double>.filled(7, 0);
  final occurrences = List<int>.filled(7, 0);
  for (var i = 0; i < days; i++) {
    occurrences[start.add(Duration(days: i)).weekday - 1]++;
  }
  for (final t in txns) {
    if (!isApproved(t)) continue;
    final d = localTime(t);
    if (d == null) continue;
    final day = _calendarDays(start, d);
    if (day < 0 || day >= days) continue;
    sums[d.weekday - 1] += (t.amount ?? 0).toDouble();
  }
  return [
    for (var i = 0; i < 7; i++)
      occurrences[i] == 0 ? 0.0 : sums[i] / occurrences[i],
  ];
}

List<double> _byHour(
  Iterable<TransactionResponse> txns,
  DateTime start,
  int days,
) {
  final sums = List<double>.filled(24, 0);
  for (final t in txns) {
    if (!isApproved(t)) continue;
    final d = localTime(t);
    if (d == null) continue;
    final day = _calendarDays(start, d);
    if (day < 0 || day >= days) continue;
    sums[d.hour] += (t.amount ?? 0).toDouble();
  }
  return [for (final s in sums) s / days];
}

/// Average sales per weekday (index 0 = Monday).
BusyTimes busyByWeekday({
  required Iterable<TransactionResponse> current,
  required Iterable<TransactionResponse> previous,
  required SalesWindow window,
}) {
  final cur = _byWeekday(current, window.start, window.days);
  return BusyTimes(
    current: cur,
    previous: _byWeekday(previous, window.previousStart, window.days),
    peak: _peak(cur),
  );
}

/// Average sales per hour of day (index 0 = midnight).
BusyTimes busyByHour({
  required Iterable<TransactionResponse> current,
  required Iterable<TransactionResponse> previous,
  required SalesWindow window,
}) {
  final cur = _byHour(current, window.start, window.days);
  return BusyTimes(
    current: cur,
    previous: _byHour(previous, window.previousStart, window.days),
    peak: _peak(cur),
  );
}

// ── Multi-terminal paging ───────────────────────────────────────────────

/// When several terminals' pages are merged, an item is safe to show only
/// once every terminal that still has more pages has loaded past it;
/// otherwise a later page could slot in above it. [buffer] is sorted newest
/// first; [unfinishedTails] are the oldest loaded dates of the terminals
/// that still have more.
List<TransactionResponse> mergedVisible(
  List<TransactionResponse> buffer,
  Iterable<String?> unfinishedTails,
) {
  final tails = unfinishedTails.whereType<String>().toList();
  if (tails.isEmpty) return buffer;
  final watermark = tails.reduce((a, b) => a.compareTo(b) >= 0 ? a : b);
  return buffer
      .where((t) => (t.transactionDate ?? '').compareTo(watermark) >= 0)
      .toList();
}

// ── Transaction fee summary ─────────────────────────────────────────────

/// Approved sales and fees for one card scheme (or the total).
class FeeRow {
  const FeeRow({
    required this.scheme,
    required this.count,
    required this.gross,
    required this.fees,
  });
  final String scheme;
  final int count;
  final double gross;
  final double fees;

  double get net => gross - fees;

  /// Fees as a percentage of sales; 0 when nothing sold.
  double get rate => gross == 0 ? 0 : fees / gross * 100;
}

class FeeSummary {
  const FeeSummary({required this.rows, required this.total});

  /// Busiest scheme first.
  final List<FeeRow> rows;
  final FeeRow total;
}

/// Fees per card scheme over approved transactions. Built from the
/// transaction list (fees in naira per row) rather than the sales report.
FeeSummary feeSummary(Iterable<TransactionResponse> txns) {
  final acc = <String, ({int count, double gross, double fees})>{};
  for (final t in txns) {
    if (!isApproved(t)) continue;
    final scheme = (t.scheme ?? '').trim().isEmpty
        ? 'OTHER'
        : t.scheme!.trim().toUpperCase();
    final prev = acc[scheme] ?? (count: 0, gross: 0.0, fees: 0.0);
    acc[scheme] = (
      count: prev.count + 1,
      gross: prev.gross + (t.amount ?? 0).toDouble(),
      fees: prev.fees + (t.fee ?? 0).toDouble(),
    );
  }
  final rows = [
    for (final e in acc.entries)
      FeeRow(
        scheme: e.key,
        count: e.value.count,
        gross: e.value.gross,
        fees: e.value.fees,
      ),
  ]..sort((a, b) => b.gross.compareTo(a.gross));
  return FeeSummary(
    rows: rows,
    total: FeeRow(
      scheme: 'TOTAL',
      count: rows.fold(0, (a, r) => a + r.count),
      gross: rows.fold(0.0, (a, r) => a + r.gross),
      fees: rows.fold(0.0, (a, r) => a + r.fees),
    ),
  );
}

/// Fees per card scheme from the sales report's own breakdown. Only
/// trustworthy once the backend reports fees in naira (`salesFilters`);
/// covers the whole window however many sales it has.
FeeSummary feeSummaryFromReport(MerchantSalesReportResponse r) {
  final acc = <String, ({int count, double gross, double fees})>{};
  for (final s in r.cardSchemeBreakdown) {
    final raw = (s.cardScheme ?? '').trim().toUpperCase();
    final scheme = raw.isEmpty || raw == 'UNKNOWN' ? 'OTHER' : raw;
    final prev = acc[scheme] ?? (count: 0, gross: 0.0, fees: 0.0);
    acc[scheme] = (
      count: prev.count + (s.transactionCount ?? 0),
      gross: prev.gross + (s.amount ?? 0).toDouble(),
      fees: prev.fees + (s.fees ?? s.totalFees ?? 0).toDouble(),
    );
  }
  final rows = [
    for (final e in acc.entries)
      if (e.value.count > 0 || e.value.gross > 0)
        FeeRow(
          scheme: e.key,
          count: e.value.count,
          gross: e.value.gross,
          fees: e.value.fees,
        ),
  ]..sort((a, b) => b.gross.compareTo(a.gross));
  return FeeSummary(
    rows: rows,
    total: FeeRow(
      scheme: 'TOTAL',
      count: rows.fold(0, (a, r) => a + r.count),
      gross: rows.fold(0.0, (a, r) => a + r.gross),
      fees: rows.fold(0.0, (a, r) => a + r.fees),
    ),
  );
}

String _csvCell(Object? v) {
  final s = '${v ?? ''}';
  return s.contains(RegExp('[",\n\r]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String _csvRow(List<Object?> cells) => cells.map(_csvCell).join(',');

/// A spreadsheet-ready export for an accountant: one line per approved
/// transaction, then the fee summary per card scheme. Amounts are plain
/// numbers in [currency] with two decimals.
String feeSummaryCsv({
  required Iterable<TransactionResponse> txns,
  required String business,
  required String currency,
  required DateTime from,
  required DateTime to,
  String Function(String tid)? terminalName,
}) {
  String d(DateTime x) =>
      '${x.year}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
  String t(DateTime x) =>
      '${x.hour.toString().padLeft(2, '0')}:${x.minute.toString().padLeft(2, '0')}';
  String m(num v) => v.toStringAsFixed(2);

  final approved = latestTransactions(
    txns.where(isApproved),
    1 << 30,
  ).reversed.toList();
  final summary = feeSummary(approved);
  final lines = <String>[
    _csvRow(['Business', business]),
    _csvRow(['Period', '${d(from)} to ${d(to)}']),
    _csvRow(['Currency', currency]),
    '',
    _csvRow([
      'Date',
      'Time',
      'Reference',
      'Terminal',
      'Card scheme',
      'Card',
      'Amount',
      'Fee',
      'Net',
    ]),
    for (final x in approved)
      _csvRow([
        if (localTime(x) case final at?) d(at) else '',
        if (localTime(x) case final at?) t(at) else '',
        x.reference,
        (x.tid ?? '').isEmpty ? '' : terminalName?.call(x.tid!) ?? x.tid,
        x.scheme,
        x.maskedPan,
        m(x.amount ?? 0),
        m(x.fee ?? 0),
        m((x.amount ?? 0) - (x.fee ?? 0)),
      ]),
    '',
    _csvRow(['Card scheme', 'Transactions', 'Gross', 'Fees', 'Net', 'Rate %']),
    for (final r in [...summary.rows, summary.total])
      _csvRow([
        r.scheme == 'TOTAL' ? 'Total' : r.scheme,
        r.count,
        m(r.gross),
        m(r.fees),
        m(r.net),
        r.rate.toStringAsFixed(2),
      ]),
  ];
  return '${lines.join('\r\n')}\r\n';
}

// ── Customisable layout ─────────────────────────────────────────────────

/// Cards on the Sales overview, in their default order.
enum OverviewCard {
  gross,
  recent,
  terminals,
  feeSummary,
  breakdown,
  busyTimes,
  refunds,
  export,
}

/// Order and visibility of the overview cards, saved per device.
class OverviewLayout {
  const OverviewLayout({required this.order, required this.hidden});

  final List<OverviewCard> order;
  final Set<OverviewCard> hidden;

  static const defaults = OverviewLayout(
    order: OverviewCard.values,
    hidden: <OverviewCard>{},
  );

  /// Cards that can't be switched off.
  static const pinned = {OverviewCard.gross};

  List<OverviewCard> get visible =>
      order.where((c) => !hidden.contains(c)).toList();

  bool get isDefault =>
      hidden.isEmpty &&
      order.length == OverviewCard.values.length &&
      [
        for (var i = 0; i < order.length; i++)
          order[i] == OverviewCard.values[i],
      ].every((x) => x);

  OverviewLayout copyWith({
    List<OverviewCard>? order,
    Set<OverviewCard>? hidden,
  }) =>
      OverviewLayout(order: order ?? this.order, hidden: hidden ?? this.hidden);

  String encode() => jsonEncode({
    'order': [for (final c in order) c.name],
    'hidden': [for (final c in hidden) c.name],
  });

  /// Reads a saved layout, ignoring unknown cards and appending any card
  /// added since it was saved. Garbage falls back to [defaults].
  static OverviewLayout decode(String? raw) {
    if (raw == null || raw.isEmpty) return defaults;
    try {
      final json = jsonDecode(raw);
      if (json is! Map) return defaults;
      final byName = {for (final c in OverviewCard.values) c.name: c};
      List<OverviewCard> read(Object? v) => [
        if (v is List)
          for (final e in v)
            if (byName[e] != null) byName[e]!,
      ];
      final order = <OverviewCard>[];
      for (final c in read(json['order'])) {
        if (!order.contains(c)) order.add(c);
      }
      for (final c in OverviewCard.values) {
        if (!order.contains(c)) order.add(c);
      }
      final hidden = read(json['hidden']).toSet()..removeAll(pinned);
      return OverviewLayout(order: order, hidden: hidden);
    } catch (_) {
      return defaults;
    }
  }
}
