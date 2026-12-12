import '../../../core/config/screenshot_mode.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/models/business_models.dart';
import '../../../core/config/app_config_provider.dart';
import '../../../core/api/models/insights_models.dart';
import '../../../core/api/models/staff_models.dart';
import '../../../core/api/models/merchant_models.dart';
import '../../../core/api/models/transaction_models.dart';
import '../../../core/api/models/wallet_models.dart';
import '../../../shared/widgets/date_range_chip.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../insights/insights_stats.dart';
import '../../reports/card_analytics.dart';
import '../../reports/sales_overview.dart';
import '../data/merchant_repository.dart';
export '../data/merchant_repository.dart' show MerchantSummaryItem;

final _midProvider = Provider<String?>((ref) {
  return ref.watch(authControllerProvider).mid;
});

final summaryProvider = FutureProvider<MerchantSettlementSummary>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) {
    return Future.error(
      Exception('No merchant context yet — please re-login.'),
    );
  }
  return ref.watch(merchantRepositoryProvider).fetchSummary(mid: mid);
});

class SalesPeriodNotifier extends Notifier<String> {
  @override
  String build() => screenshotSalesPeriod ?? 'WEEKLY';

  void set(String value) => state = value;
}

final salesPeriodProvider = NotifierProvider<SalesPeriodNotifier, String>(
  SalesPeriodNotifier.new,
);

/// Terminals the Sales screen is filtered to; empty means all of them.
/// Cleared when the merchant changes.
class SalesTerminalFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(_midProvider);
    return const {};
  }

  void set(Set<String> tids) => state = Set.unmodifiable(tids);
}

final salesTerminalFilterProvider =
    NotifierProvider<SalesTerminalFilter, Set<String>>(SalesTerminalFilter.new);

/// Card schemes (upper case, e.g. VISA) the Sales screen is filtered to;
/// empty means all. Only offered when the backend has `salesFilters`.
class SalesCardSchemeFilter extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(_midProvider);
    return const {};
  }

  void set(Set<String> schemes) => state = Set.unmodifiable(schemes);
}

final salesCardSchemeFilterProvider =
    NotifierProvider<SalesCardSchemeFilter, Set<String>>(
      SalesCardSchemeFilter.new,
    );

/// Whether the backend filters by several terminals and by card scheme
/// itself (`features.salesFilters` in /app/config).
final salesFiltersSupportedProvider = Provider<bool>((ref) {
  return ref.watch(appConfigProvider).asData?.value.features.salesFilters ??
      false;
});

/// A one-terminal report has no terminal breakdown, so fill it in from
/// the report's own totals.
MerchantSalesReportResponse _withTerminalRow(
  MerchantSalesReportResponse r,
  String tid,
) => r.terminalBreakdown.isNotEmpty
    ? r
    : r.copyWith(
        terminalBreakdown: [
          TerminalSummary(
            tid: tid,
            totalSales: r.totalSales,
            transactionCount: r.totalTransactionCount,
            fees: r.totalFees,
          ),
        ],
      );

bool _isForbidden(Object e) => switch (e) {
  DioException(:final response) => response?.statusCode == 403,
  ApiError(:final statusCode) => statusCode == 403,
  _ => false,
};

/// Runs a terminal-filtered sales call. A 403 there usually means a picked
/// terminal moved to another merchant, so refresh the store list and drop
/// the terminals that are no longer in it; the filter change re-runs the
/// caller. Anything else (or nothing to drop) is rethrown.
Future<T> _dropStaleTerminalsOn403<T>(
  Ref ref,
  String mid,
  List<String> tids,
  Future<T> Function() call,
) async {
  try {
    return await call();
  } catch (e) {
    if (tids.isEmpty || !_isForbidden(e)) rethrow;
    List<TerminalResponse>? fresh;
    try {
      fresh = await ref
          .read(merchantRepositoryProvider)
          .fetchTerminalsDetailed(mid: mid);
    } catch (_) {}
    if (fresh == null) rethrow;
    ref.invalidate(terminalsProvider);
    final known = {
      for (final t in fresh)
        if ((t.tid ?? '').isNotEmpty) t.tid!,
    };
    final kept = tids.where(known.contains).toSet();
    if (kept.length == tids.length) rethrow;
    ref.read(salesTerminalFilterProvider.notifier).set(kept);
    rethrow;
  }
}

/// Sales report for the chosen period, terminals and card schemes, with
/// the previous period's totals.
///
/// Dates are always sent as a CUSTOM range matching the app's window: the
/// backend has no YEARLY period and its WEEKLY spans eight days. Without
/// `salesFilters`, several terminals are fetched one by one and merged,
/// and the card-scheme filter is not applied.
final salesReportProvider = FutureProvider<MerchantSalesReportResponse>((
  ref,
) async {
  final mid = ref.watch(_midProvider);
  final period = ref.watch(salesPeriodProvider);
  final tids = tidsFromKey(tidsKey(ref.watch(salesTerminalFilterProvider)));
  final schemes = tidsFromKey(
    tidsKey(ref.watch(salesCardSchemeFilterProvider)),
  );
  final server = ref.watch(salesFiltersSupportedProvider);
  if (mid == null || mid.isEmpty) throw _noMerchant();
  final repo = ref.watch(merchantRepositoryProvider);
  final w = SalesWindow.of(period, DateTime.now());

  Future<MerchantSalesReportResponse> fetch({
    String? tid,
    List<String> tids = const [],
    List<String> schemes = const [],
  }) => repo.fetchSales(
    mid: mid,
    tid: tid,
    tids: tids,
    cardSchemes: schemes,
    period: 'CUSTOM',
    startDate: w.start,
    endDate: w.end,
    compare: true,
  );

  return _dropStaleTerminalsOn403(ref, mid, tids, () async {
    if (server) {
      final r = await fetch(tids: tids, schemes: schemes);
      return tids.length == 1 ? _withTerminalRow(r, tids.single) : r;
    }
    if (tids.length <= 1) {
      if (tids.isEmpty) return fetch();
      return _withTerminalRow(await fetch(tid: tids.single), tids.single);
    }
    final reports = await Future.wait([
      for (final tid in tids)
        fetch(tid: tid).then((r) => _withTerminalRow(r, tid)),
    ]);
    return mergeSalesReports(reports);
  });
});

/// Transactions in the current and previous sales windows, narrowed to
/// the filters. Feeds the overview charts, recent list, busy times, fee
/// summary and per-terminal sparklines. [complete] is false when a window
/// hit the row cap, so totals drawn from it may be short.
typedef SalesWindowTxns = ({
  SalesWindow window,
  List<TransactionResponse> current,
  List<TransactionResponse> previous,
  bool complete,
});

const _windowRowCap = 2000;

final salesWindowTxnsProvider = FutureProvider<SalesWindowTxns>((ref) async {
  final mid = ref.watch(_midProvider);
  final period = ref.watch(salesPeriodProvider);
  final tids = tidsFromKey(tidsKey(ref.watch(salesTerminalFilterProvider)));
  final schemes = tidsFromKey(
    tidsKey(ref.watch(salesCardSchemeFilterProvider)),
  );
  final server = ref.watch(salesFiltersSupportedProvider);
  if (mid == null || mid.isEmpty) throw _noMerchant();
  final repo = ref.watch(merchantRepositoryProvider);
  final window = SalesWindow.of(period, DateTime.now());
  var complete = true;

  Future<List<TransactionResponse>> pages(
    DateTime start,
    DateTime end, {
    String? tid,
    List<String> tids = const [],
    List<String> schemes = const [],
  }) async {
    final out = <TransactionResponse>[];
    for (var page = 0; page < 10; page++) {
      final p = await repo.fetchTransactions(
        mid: mid,
        startDate: start,
        endDate: end,
        tid: tid,
        tids: tids,
        cardSchemes: schemes,
        page: page,
        size: 200,
      );
      out.addAll(p.content);
      if (p.last != false) return out;
      if (out.length >= _windowRowCap) break;
    }
    complete = false;
    return out;
  }

  Future<List<TransactionResponse>> all(DateTime start, DateTime end) async {
    if (server) return pages(start, end, tids: tids, schemes: schemes);
    if (tids.length <= 1) {
      return pages(start, end, tid: tids.isEmpty ? null : tids.single);
    }
    // One terminal per call, then merged newest first.
    final lists = await Future.wait([
      for (final t in tids) pages(start, end, tid: t),
    ]);
    return latestTransactions(lists.expand((l) => l), 1 << 30);
  }

  final results = await _dropStaleTerminalsOn403(
    ref,
    mid,
    tids,
    () => Future.wait([
      all(window.start, window.end),
      all(window.previousStart, window.previousEnd),
    ]),
  );
  return (
    window: window,
    current: results[0],
    previous: results[1],
    complete: complete,
  );
});

final settlementsProvider = FutureProvider<PageSettlementResponse>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) {
    return Future.error(
      Exception('No merchant context yet — please re-login.'),
    );
  }
  return ref
      .watch(merchantRepositoryProvider)
      .fetchSettlements(mid: mid, size: 50);
});

final merchantProfileProvider = FutureProvider<Map<String, dynamic>>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) {
    return Future.error(
      Exception('No merchant context yet — please re-login.'),
    );
  }
  return ref.watch(merchantRepositoryProvider).fetchMerchantByMid(mid);
});

/// Weekly sales used for the dashboard sparkline, independent of the
/// period the user picks on the Sales screen.
final weeklySalesProvider = FutureProvider<MerchantSalesReportResponse>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) {
    return Future.error(
      Exception('No merchant context yet — please re-login.'),
    );
  }
  return ref
      .watch(merchantRepositoryProvider)
      .fetchSales(mid: mid, period: 'WEEKLY');
});

final terminalsProvider = FutureProvider<List<TerminalResponse>>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
  return ref.watch(merchantRepositoryProvider).fetchTerminalsDetailed(mid: mid);
});

Exception _noMerchant() =>
    Exception('No merchant context yet — please re-login.');

/// Merchants the user may switch to, filtered by [query].
final merchantListProvider =
    FutureProvider.family<List<MerchantSummaryItem>, String>((ref, query) {
      return ref
          .watch(merchantRepositoryProvider)
          .searchMerchants(search: query);
    });

/// Display name for the active business: merchant profile name first,
/// then the user's tenant, then the user's own name.
final businessNameProvider = Provider<String>((ref) {
  final profileName = ref
      .watch(merchantProfileProvider)
      .asData
      ?.value['merchantName']
      ?.toString();
  if (profileName != null && profileName.isNotEmpty) return profileName;
  final user = ref.watch(authControllerProvider).user;
  final fromMe = user?.merchantName ?? '';
  if (fromMe.isNotEmpty &&
      !ref.watch(authControllerProvider).canSwitchMerchant) {
    return fromMe;
  }
  final tenant = user?.tenants.isNotEmpty == true
      ? (user!.tenants.first.name ?? '')
      : '';
  if (tenant.isNotEmpty) return tenant;
  final full = [
    user?.firstName,
    user?.lastName,
  ].whereType<String>().join(' ').trim();
  return full.isEmpty ? 'Your business' : full;
});

/// Settlement status filter for the settlements list (server-side).
class SettlementStatusFilter extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? v) => state = v;
}

final settlementStatusProvider =
    NotifierProvider<SettlementStatusFilter, String?>(
      SettlementStatusFilter.new,
    );

final filteredSettlementsProvider = FutureProvider<PageSettlementResponse>((
  ref,
) {
  final mid = ref.watch(_midProvider);
  final status = ref.watch(settlementStatusProvider);
  if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
  return ref
      .watch(merchantRepositoryProvider)
      .fetchSettlements(mid: mid, status: status, size: 50);
});

final walletProvider = FutureProvider<WalletResponse>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
  return ref.watch(merchantRepositoryProvider).fetchWallet(mid);
});

/// Query for the transactions list. Dates are inclusive, in Lagos time.
typedef TransactionQuery = ({String? status, String? last4, int days});

final transactionsProvider =
    FutureProvider.family<PageTransactionResponse, TransactionQuery>((ref, q) {
      final mid = ref.watch(_midProvider);
      if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
      final now = DateTime.now();
      return ref
          .watch(merchantRepositoryProvider)
          .fetchTransactions(
            mid: mid,
            startDate: now.subtract(Duration(days: q.days)),
            endDate: now,
            status: q.status,
            last4: q.last4,
            size: 50,
          );
    });

/// Latest transactions for the dashboard activity feed.
final recentTransactionsProvider = FutureProvider<PageTransactionResponse>((
  ref,
) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
  // The backend defaults to "today" without dates; ask for the last 30 days.
  final now = DateTime.now();
  return ref
      .watch(merchantRepositoryProvider)
      .fetchTransactions(
        mid: mid,
        startDate: now.subtract(const Duration(days: 30)),
        endDate: now,
        size: 40, // Home shows 8 after role/terminal scoping
      );
});

/// Days covered by a sales period code.
int periodDays(String period) => switch (period) {
  'DAILY' => 1,
  'WEEKLY' => 7,
  'MONTHLY' => 30,
  'YEARLY' => 365,
  _ => 7,
};

/// All transactions inside a sales period, used to draw the daily chart
/// since the report itself has no daily breakdown.
final periodTransactionsProvider =
    FutureProvider.family<PageTransactionResponse, String>((ref, period) {
      final mid = ref.watch(_midProvider);
      if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
      final now = DateTime.now();
      return ref
          .watch(merchantRepositoryProvider)
          .fetchTransactions(
            mid: mid,
            startDate: now.subtract(Duration(days: periodDays(period) - 1)),
            endDate: now,
            size: 500,
          );
    });

/// Sum of approved amounts per calendar day over the last [days] days,
/// oldest first. Days with no sales are zero.
List<double> dailyTotals(List<TransactionResponse> txns, int days) {
  final now = DateTime.now();
  final start = DateTime(
    now.year,
    now.month,
    now.day,
  ).subtract(Duration(days: days - 1));
  final totals = List<double>.filled(days, 0);
  for (final t in txns) {
    if ((t.status ?? '').toUpperCase() != 'APPROVED') continue;
    final d = DateTime.tryParse(t.transactionDate ?? '')?.toLocal();
    if (d == null) continue;
    final i = DateTime(d.year, d.month, d.day).difference(start).inDays;
    if (i >= 0 && i < days) totals[i] += (t.amount ?? 0).toDouble();
  }
  return totals;
}

final transactionDetailProvider =
    FutureProvider.family<TransactionResponse, String>((ref, reference) {
      final mid = ref.watch(_midProvider);
      if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
      return ref
          .watch(merchantRepositoryProvider)
          .fetchTransaction(reference, mid: mid);
    });

final statementsProvider = FutureProvider.family<List<StatementResponse>, int>((
  ref,
  year,
) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
  return ref
      .watch(merchantRepositoryProvider)
      .fetchStatements(mid: mid, year: year);
});

/// Server-side merchant preferences with optimistic updates.
class PreferencesController extends AsyncNotifier<MerchantPreferences> {
  @override
  Future<MerchantPreferences> build() {
    final mid = ref.watch(_midProvider);
    if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
    return ref.watch(merchantRepositoryProvider).fetchPreferences(mid: mid);
  }

  Future<void> save({
    bool? dailySettlementReport,
    bool? monthlySettlementReport,
    List<String>? reportRecipients,
    String? language,
    bool? pushEnabled,
    num? dailyTarget,
    num? monthlyTarget,
  }) async {
    final mid = ref.read(_midProvider);
    if (mid == null || mid.isEmpty) throw _noMerchant();
    final previous = state.asData?.value;
    if (previous != null) {
      state = AsyncData(
        previous.copyWith(
          dailyTarget: dailyTarget ?? previous.dailyTarget,
          monthlyTarget: monthlyTarget ?? previous.monthlyTarget,
          dailySettlementReport:
              dailySettlementReport ?? previous.dailySettlementReport,
          monthlySettlementReport:
              monthlySettlementReport ?? previous.monthlySettlementReport,
          reportRecipients: reportRecipients ?? previous.reportRecipients,
          language: language ?? previous.language,
          pushEnabled: pushEnabled ?? previous.pushEnabled,
        ),
      );
    }
    try {
      final saved = await ref
          .read(merchantRepositoryProvider)
          .updatePreferences(
            mid: mid,
            dailySettlementReport: dailySettlementReport,
            monthlySettlementReport: monthlySettlementReport,
            reportRecipients: reportRecipients,
            language: language,
            pushEnabled: pushEnabled,
            dailyTarget: dailyTarget,
            monthlyTarget: monthlyTarget,
          );
      state = AsyncData(saved);
    } catch (e) {
      if (previous != null) state = AsyncData(previous);
      rethrow;
    }
  }
}

final preferencesProvider =
    AsyncNotifierProvider<PreferencesController, MerchantPreferences>(
      PreferencesController.new,
    );

/// Notification feed with unread count; marks everything read on open.
class NotificationsController extends AsyncNotifier<NotificationFeed> {
  @override
  Future<NotificationFeed> build() {
    final mid = ref.watch(_midProvider);
    if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
    return ref.watch(merchantRepositoryProvider).fetchNotifications(mid: mid);
  }

  /// Optimistically marks an alert reviewed, then tells the backend.
  Future<void> acknowledge(String id) async {
    final current = state.asData?.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        content: [
          for (final n in current.content)
            if (n.id == id) n.copyWith(acknowledged: true, read: true) else n,
        ],
      ),
    );
    try {
      await ref.read(merchantRepositoryProvider).acknowledgeNotification(id);
    } catch (_) {
      ref.invalidateSelf();
      rethrow;
    }
  }

  Future<void> markAllRead() async {
    final mid = ref.read(_midProvider);
    final current = state.asData?.value;
    if (mid == null || current == null || current.unreadCount == 0) return;
    state = AsyncData(
      current.copyWith(
        unreadCount: 0,
        content: [for (final n in current.content) n.copyWith(read: true)],
      ),
    );
    try {
      await ref
          .read(merchantRepositoryProvider)
          .markAllNotificationsRead(mid: mid);
    } catch (_) {
      // Keep the optimistic state; the next refresh reconciles it.
    }
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsController, NotificationFeed>(
      NotificationsController.new,
    );

// ── Paged lists ─────────────────────────────────────────────────────

/// Inclusive date window plus optional filters for the transactions list.
typedef TransactionFilter = ({
  String? status,
  String? last4,
  DateTime start,
  DateTime end,

  /// Terminal ids from [tidsKey]; null for all terminals.
  String? tids,

  /// Card schemes from [tidsKey]; null for all. Needs `salesFilters`.
  String? schemes,
});

typedef SettlementFilter = ({String? status, DateTime? start, DateTime? end});

class Paged<T> {
  const Paged({
    required this.items,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.total,
  });
  final List<T> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final int? total;

  Paged<T> copyWith({
    List<T>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    int? total,
  }) => Paged(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    total: total ?? this.total,
  );
}

const _pageSize = 40;

/// Transactions for a filter, loaded a page at a time. Call [loadMore]
/// when the list nears its end.
///
/// The endpoint filters by one terminal, so a filter on several pages
/// through each terminal separately and merges them newest first.
class TransactionsList extends AsyncNotifier<Paged<TransactionResponse>> {
  TransactionsList(this.filter);
  final TransactionFilter filter;

  // Multi-terminal state: next page and whether more exist, per terminal.
  final _nextPage = <String, int>{};
  final _hasMore = <String, bool>{};
  final _tails = <String, String?>{};
  final _totals = <String, int>{};
  var _buffer = <TransactionResponse>[];

  List<String> get _tids => tidsFromKey(filter.tids);
  bool _server = false;

  /// Several terminals merged on the phone (backend without
  /// `salesFilters`).
  bool get _merging => !_server && _tids.length > 1;

  Future<PageTransactionResponse> _fetch(int page, {String? tid}) {
    final mid = ref.read(_midProvider);
    if (mid == null || mid.isEmpty) throw _noMerchant();
    final tids = _tids;
    return ref
        .read(merchantRepositoryProvider)
        .fetchTransactions(
          mid: mid,
          startDate: filter.start,
          endDate: filter.end,
          tid: tid ?? (tids.length == 1 ? tids.single : null),
          tids: _server && tids.length > 1 ? tids : const [],
          cardSchemes: _server ? tidsFromKey(filter.schemes) : const [],
          status: filter.status,
          last4: filter.last4,
          page: page,
          size: _pageSize,
        );
  }

  /// Fetches the next page of every terminal that has more, then returns
  /// what is safe to show. Keeps going while too little is visible to
  /// fill a screen.
  Future<Paged<TransactionResponse>> _loadMulti() async {
    for (var round = 0; round < 5; round++) {
      final pending = [
        for (final t in _tids)
          if (_hasMore[t] ?? true) t,
      ];
      if (pending.isEmpty) break;
      final pages = await Future.wait([
        for (final t in pending) _fetch(_nextPage[t] ?? 0, tid: t),
      ]);
      for (var i = 0; i < pending.length; i++) {
        final t = pending[i];
        final p = pages[i];
        _nextPage[t] = (_nextPage[t] ?? 0) + 1;
        _hasMore[t] = p.last == false && p.content.isNotEmpty;
        _totals[t] = p.totalElements ?? _totals[t] ?? 0;
        if (p.content.isNotEmpty) _tails[t] = p.content.last.transactionDate;
        _buffer.addAll(p.content);
      }
      _buffer.sort(
        (a, b) => (b.transactionDate ?? '').compareTo(a.transactionDate ?? ''),
      );
      if (_visible().length >= _pageSize) break;
    }
    final more = _tids.any((t) => _hasMore[t] ?? true);
    return Paged(
      items: _visible(),
      page: 0,
      hasMore: more,
      total: _totals.values.fold<int>(0, (a, b) => a + b),
    );
  }

  List<TransactionResponse> _visible() => mergedVisible(_buffer, [
    for (final t in _tids)
      if (_hasMore[t] ?? true) _tails[t],
  ]);

  @override
  Future<Paged<TransactionResponse>> build() async {
    ref.watch(_midProvider);
    _server = ref.watch(salesFiltersSupportedProvider);
    if (_merging) {
      _nextPage.clear();
      _hasMore.clear();
      _tails.clear();
      _totals.clear();
      _buffer = [];
      return _loadMulti();
    }
    final p = await _fetch(0);
    return Paged(
      items: p.content,
      page: 0,
      hasMore: p.last == false,
      total: p.totalElements,
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      if (_merging) {
        state = AsyncData(await _loadMulti());
        return;
      }
      final p = await _fetch(current.page + 1);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...p.content],
          page: current.page + 1,
          hasMore: p.last == false,
          loadingMore: false,
          total: p.totalElements,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }
}

final transactionsListProvider =
    AsyncNotifierProvider.family<
      TransactionsList,
      Paged<TransactionResponse>,
      TransactionFilter
    >(TransactionsList.new);

class SettlementsList extends AsyncNotifier<Paged<SettlementResponse>> {
  SettlementsList(this.filter);
  final SettlementFilter filter;

  Future<PageSettlementResponse> _fetch(int page) {
    final mid = ref.read(_midProvider);
    if (mid == null || mid.isEmpty) throw _noMerchant();
    return ref
        .read(merchantRepositoryProvider)
        .fetchSettlements(
          mid: mid,
          status: filter.status,
          startDate: filter.start,
          endDate: filter.end,
          page: page,
          size: _pageSize,
        );
  }

  @override
  Future<Paged<SettlementResponse>> build() async {
    ref.watch(_midProvider);
    final p = await _fetch(0);
    return Paged(
      items: p.content,
      page: 0,
      hasMore: p.last == false,
      total: p.totalElements,
    );
  }

  Future<void> loadMore() async {
    final current = state.asData?.value;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final p = await _fetch(current.page + 1);
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...p.content],
          page: current.page + 1,
          hasMore: p.last == false,
          loadingMore: false,
          total: p.totalElements,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(loadingMore: false));
    }
  }
}

final settlementsListProvider =
    AsyncNotifierProvider.family<
      SettlementsList,
      Paged<SettlementResponse>,
      SettlementFilter
    >(SettlementsList.new);

/// Every transaction in [w], following pages until the backend says it
/// is done (capped at 2000 rows). Powers Insights' offline fallback.
final windowTransactionsProvider =
    FutureProvider.family<List<TransactionResponse>, DateWindow>((
      ref,
      w,
    ) async {
      final mid = ref.watch(_midProvider);
      if (mid == null || mid.isEmpty) throw _noMerchant();
      final repo = ref.watch(merchantRepositoryProvider);
      final out = <TransactionResponse>[];
      for (var page = 0; page < 10; page++) {
        final p = await repo.fetchTransactions(
          mid: mid,
          startDate: w.from,
          endDate: w.to,
          page: page,
          size: 200,
        );
        out.addAll(p.content);
        if (p.last != false || out.length >= 2000) break;
      }
      return out;
    });

/// Every transaction in the last [days] days (see
/// [windowTransactionsProvider]).
final allTransactionsProvider =
    FutureProvider.family<List<TransactionResponse>, int>(
      (ref, days) =>
          ref.watch(windowTransactionsProvider(DateWindow.days(days)).future),
    );

/// Insights for a preset or picked window. Uses the backend's reporting
/// endpoints (Lagos-time buckets, previous-period comparison) and falls
/// back to summing the transaction list on the phone if they are not
/// reachable, so the screen keeps working on older backends.
final insightsProvider = FutureProvider.family<InsightsStats, DateWindow>((
  ref,
  w,
) async {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) throw _noMerchant();
  final repo = ref.watch(merchantRepositoryProvider);
  final realNow = DateTime.now();
  final today = DateTime(realNow.year, realNow.month, realNow.day);
  final start = DateTime(w.from.year, w.from.month, w.from.day);
  final end = DateTime(w.to.year, w.to.month, w.to.day);
  final days = w.dayCount;
  // The stats are laid out relative to the window's last day.
  final now = end.isBefore(today) ? w.to : realNow;
  final monthStart = DateTime(realNow.year, realNow.month, 1);
  try {
    final results = await Future.wait<Object>([
      repo.fetchSummaryComparison(mid: mid, start: start, end: end),
      repo.fetchWeekday(mid: mid, start: start, end: end),
      repo.fetchHourly(mid: mid, start: start, end: end),
      repo.fetchByTerminal(mid: mid, start: start, end: end),
      repo.fetchTimeseries(mid: mid, start: start, end: end),
      repo.fetchTimeseries(mid: mid, start: monthStart, end: today),
    ]);
    return InsightsStats.fromReports(
      comparison: results[0] as SummaryComparison,
      weekday: results[1] as List<WeekdayBucket>,
      hourly: results[2] as List<HourBucket>,
      terminals: results[3] as List<TerminalBucket>,
      series: results[4] as List<DayPoint>,
      monthSeries: results[5] as List<DayPoint>,
      days: days,
      now: now,
    );
  } on DioException catch (e) {
    // Offline: let the caller show the offline state, not stale maths.
    if (MerchantRepository.isOffline(e)) rethrow;
    final txns = await ref.watch(windowTransactionsProvider(w).future);
    return InsightsStats.compute(txns, days, now: now);
  }
});

/// Card analytics for the Sales period (all terminals: these endpoints
/// don't take a terminal filter). Each breakdown is fetched on its own;
/// one the backend doesn't have yet (404/405/501) comes back null and its
/// card is hidden, so the tab works before and after the engine deploy.
final cardAnalyticsProvider = FutureProvider<CardAnalytics>((ref) async {
  final mid = ref.watch(_midProvider);
  final period = ref.watch(salesPeriodProvider);
  if (mid == null || mid.isEmpty) throw _noMerchant();
  final repo = ref.watch(merchantRepositoryProvider);
  final w = SalesWindow.of(period, DateTime.now());

  Future<T?> optional<T>(Future<T> call) async {
    try {
      return await call;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404 || status == 405 || status == 501) return null;
      rethrow;
    }
  }

  Future<List<ApprovalBucket>?> buckets(String name, {int? limit}) => optional(
    repo.fetchApprovalBuckets(
      name,
      mid: mid,
      start: w.start,
      end: w.end,
      limit: limit,
    ),
  );

  final r = await Future.wait<Object?>([
    buckets('by-scheme'),
    buckets('by-bank', limit: 10),
    buckets('by-entry-mode'),
    buckets('by-online-offline'),
    optional(repo.fetchDeclineGroups(mid: mid, start: w.start, end: w.end)),
  ]);
  return CardAnalytics(
    schemes: r[0] as List<ApprovalBucket>?,
    banks: r[1] as List<ApprovalBucket>?,
    entryModes: r[2] as List<ApprovalBucket>?,
    onlineOffline: r[3] as List<ApprovalBucket>?,
    declines: r[4] as List<DeclineGroup>?,
  );
});

/// Platform-wide card analytics for the Sales period. Only fetched for
/// ADMIN / SUPER_ADMIN (null for everyone else). A breakdown the backend
/// refuses (403) or lacks (404/405/501) is null and its card hidden.
final platformAnalyticsProvider = FutureProvider<PlatformAnalytics?>((
  ref,
) async {
  if (!ref.watch(authControllerProvider.select((a) => a.isPlatformAdmin))) {
    return null;
  }
  final period = ref.watch(salesPeriodProvider);
  final repo = ref.watch(merchantRepositoryProvider);
  final w = SalesWindow.of(period, DateTime.now());
  final (start, end) = (w.start, w.end);

  Future<T?> optional<T>(Future<T> call) async {
    try {
      return await call;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (const {403, 404, 405, 501}.contains(status)) return null;
      rethrow;
    }
  }

  final r = await Future.wait<Object?>([
    optional(repo.fetchAdminApprovalBuckets('by-cvm', start: start, end: end)),
    optional(
      repo.fetchAdminApprovalBuckets('by-geography', start: start, end: end),
    ),
    optional(repo.fetchAdminFallbackRate(start: start, end: end)),
    optional(repo.fetchAdminReversalRate(start: start, end: end)),
    optional(repo.fetchAdminLatency(start: start, end: end)),
    optional(repo.fetchAdminIssuerLatency(start: start, end: end)),
    optional(repo.fetchAdminDeclineGroups(start: start, end: end)),
    optional(repo.fetchAdminRepeatDeclines(start: start, end: end)),
  ]);
  return PlatformAnalytics(
    cvm: r[0] as List<ApprovalBucket>?,
    geography: r[1] as List<ApprovalBucket>?,
    fallback: r[2] as RateStat?,
    reversal: r[3] as RateStat?,
    latency: r[4] as LatencyStats?,
    issuers: r[5] as List<IssuerLatency>?,
    declines: r[6] as List<DeclineGroup>?,
    repeatDeclines: r[7] as List<RepeatDecline>?,
  );
});

final staffProvider = FutureProvider<List<StaffMember>>((ref) {
  final mid = ref.watch(_midProvider);
  if (mid == null || mid.isEmpty) return Future.error(_noMerchant());
  return ref.watch(merchantRepositoryProvider).fetchStaff(mid: mid);
});
