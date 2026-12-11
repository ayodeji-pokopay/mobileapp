/// Pure helpers behind the Sales → Analytics tab. No Flutter imports.
library;

import '../../core/api/models/insights_models.dart';

/// Everything the Analytics tab shows for one period. A null list means
/// the backend doesn't offer that breakdown yet, so its card is hidden.
class CardAnalytics {
  const CardAnalytics({
    this.schemes,
    this.banks,
    this.entryModes,
    this.onlineOffline,
    this.declines,
  });

  final List<ApprovalBucket>? schemes;
  final List<ApprovalBucket>? banks;
  final List<ApprovalBucket>? entryModes;
  final List<ApprovalBucket>? onlineOffline;
  final List<DeclineGroup>? declines;

  bool get isUnavailable =>
      schemes == null &&
      banks == null &&
      entryModes == null &&
      onlineOffline == null &&
      declines == null;

  /// Overall attempts and approvals. Every breakdown covers the same
  /// sales, so take the first one the backend sent (bank is top-N only).
  ApprovalTotals? get totals {
    for (final list in [schemes, entryModes, onlineOffline]) {
      if (list != null) return ApprovalTotals.of(list);
    }
    return null;
  }

  /// Chip cards that had to be swiped.
  int get fallbackCount => (entryModes ?? const <ApprovalBucket>[])
      .where((b) => b.label == 'FALLBACK')
      .fold(0, (a, b) => a + b.count);
}

class ApprovalTotals {
  const ApprovalTotals({
    required this.count,
    required this.approved,
    required this.approvedAmount,
  });

  factory ApprovalTotals.of(Iterable<ApprovalBucket> buckets) => ApprovalTotals(
    count: buckets.fold(0, (a, b) => a + b.count),
    approved: buckets.fold(0, (a, b) => a + b.approved),
    approvedAmount: buckets.fold(0.0, (a, b) => a + b.approvedAmount),
  );

  final int count;
  final int approved;
  final double approvedAmount;

  /// Percent 0–100; 0 when there were no attempts.
  double get rate => count == 0 ? 0 : approved / count * 100;
}

/// Rows worth showing: labels with at least one attempt, in the order the
/// backend sent them, except UNKNOWN ("not recorded") which goes last.
List<ApprovalBucket> visibleBuckets(Iterable<ApprovalBucket> buckets) {
  final rows = buckets.where((b) => b.count > 0).toList();
  return [
    ...rows.where((b) => b.label != 'UNKNOWN'),
    ...rows.where((b) => b.label == 'UNKNOWN'),
  ];
}

/// Decline groups with at least one decline, largest first.
List<DeclineGroup> visibleDeclines(Iterable<DeclineGroup> groups) =>
    groups.where((g) => g.count > 0).toList()
      ..sort((a, b) => b.count.compareTo(a.count));

/// "92.39%": rates are shown exactly as the backend rounds them.
String formatRatePct(num rate) => '${rate.toStringAsFixed(2)}%';

/// Platform-wide analytics for Pokopay admins (every merchant in the
/// admin's tenant, or all tenants for SUPER_ADMIN). Null = not available.
class PlatformAnalytics {
  const PlatformAnalytics({
    this.cvm,
    this.geography,
    this.fallback,
    this.reversal,
    this.latency,
    this.issuers,
    this.declines,
    this.repeatDeclines,
  });

  final List<ApprovalBucket>? cvm;
  final List<ApprovalBucket>? geography;
  final RateStat? fallback;
  final RateStat? reversal;
  final LatencyStats? latency;
  final List<IssuerLatency>? issuers;
  final List<DeclineGroup>? declines;
  final List<RepeatDecline>? repeatDeclines;

  bool get isUnavailable =>
      cvm == null &&
      geography == null &&
      fallback == null &&
      reversal == null &&
      latency == null &&
      issuers == null &&
      declines == null &&
      repeatDeclines == null;
}

/// "1.21 s" from milliseconds; "–" when not measured.
String formatSeconds(double? ms) =>
    ms == null ? '–' : '${(ms / 1000).toStringAsFixed(2)} s';
