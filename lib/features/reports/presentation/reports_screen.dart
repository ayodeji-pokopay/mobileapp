import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/models/business_models.dart';
import '../../../core/api/models/insights_models.dart';
import '../../../core/api/models/merchant_models.dart';
import '../../../core/api/models/transaction_models.dart';
import '../../../core/config/app_config_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/error_text.dart';
import '../../../shared/format.dart';
import '../../../shared/pdf/pokopay_pdf.dart';
import '../../../shared/pdf_share.dart';
import '../../../shared/widgets/async_slot.dart';
import '../../../shared/widgets/bottom_nav.dart';
import '../../../shared/widgets/card_brand_logo.dart';
import '../../../shared/widgets/charts.dart';
import '../../../shared/widgets/date_range_chip.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/list_card.dart';
import '../../../shared/widgets/offline_banner.dart';
import '../../../shared/widgets/pill_tabs.dart';
import '../../../shared/widgets/pills.dart';
import '../../../shared/widgets/round_icon_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../merchant/presentation/merchant_providers.dart';
import '../card_analytics.dart';
import '../sales_overview.dart';
import 'receipt_sheet.dart';
import 'transaction_style.dart';

part 'analytics_tab.dart';
part 'overview_cards.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  // Cashiers land on Transactions: the Overview report is refused for
  // their role by the backend today.
  late int _tab = ref.read(authControllerProvider).isStaffView ? 1 : 0;
  bool _exporting = false;

  void _notYet(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).commonFeatureComingSoon(what),
        ),
      ),
    );
  }

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final report = ref.read(salesReportProvider).asData?.value;
    if (report == null || _exporting) return;
    setState(() => _exporting = true);
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(SnackBar(content: Text(l10n.salesDownloading)));
    try {
      final period = ref.read(salesPeriodProvider);
      final bytes = await buildSalesReportPdf(
        r: report,
        business: ref.read(businessNameProvider),
        l10n: l10n,
        periodLabel: salesPeriodLabel(period, l10n),
      );
      await sharePdf(
        bytes,
        fileName:
            'pokopay-sales-${period.toLowerCase().replaceAll(':', '-')}.pdf',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.salesDownloadFailed} ${describeError(e, l10n)}',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  /// Shares a CSV of the period's approved transactions and fee summary.
  Future<void> _exportCsv() async {
    final l10n = AppLocalizations.of(context);
    final data = ref.read(salesWindowTxnsProvider).asData?.value;
    if (data == null || _exporting) return;
    setState(() => _exporting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final terminals = ref.read(terminalsProvider).asData?.value ?? const [];
      final labels = {
        for (final t in terminals)
          if ((t.tid ?? '').isNotEmpty && (t.label ?? '').isNotEmpty)
            t.tid!: t.label!,
      };
      final csv = feeSummaryCsv(
        txns: data.current,
        business: ref.read(businessNameProvider),
        currency: MoneyFormat.code,
        from: data.window.start,
        to: data.window.end,
        terminalName: (tid) => labels[tid] ?? tid,
      );
      String d(DateTime x) => DateFormat('yyyyMMdd').format(x);
      await shareFile(
        csv,
        fileName:
            'pokopay-fees-${d(data.window.start)}-${d(data.window.end)}.csv',
        mimeType: 'text/csv',
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${l10n.salesDownloadFailed} ${describeError(e, l10n)}',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(salesPeriodProvider);
    final sales = ref.watch(salesReportProvider);
    final paymentLinks =
        ref.watch(appConfigProvider).asData?.value.features.paymentLinks ??
        false;
    // Card analytics need the same sales permission as the Overview.
    final analytics = !ref.watch(authControllerProvider).isStaffView;
    final tabIds = [
      _SalesTab.overview,
      _SalesTab.transactions,
      if (analytics) _SalesTab.analytics,
      if (paymentLinks) _SalesTab.paymentLinks,
    ];
    final tabs = [
      for (final t in tabIds)
        switch (t) {
          _SalesTab.overview => l10n.salesTabOverview,
          _SalesTab.transactions => l10n.salesTabTransactions,
          _SalesTab.analytics => l10n.salesTabAnalytics,
          _SalesTab.paymentLinks => l10n.salesTabPaymentLinks,
        },
    ];
    final tab = _tab.clamp(0, tabs.length - 1);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      bottomNavigationBar: const PokoBottomNav(active: NavTab.sales),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.salesTitle, style: AppText.display(size: 28)),
                      _PlusMenu(
                        tooltip: l10n.salesAdd,
                        newSale: l10n.salesNewSale,
                        newLink: paymentLinks ? l10n.salesNewPaymentLink : null,
                        onNewSale: () => _notYet(l10n.salesNewSale),
                        onNewLink: () => _notYet(l10n.salesPaymentLinks),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  UnderlineTabs(
                    items: tabs,
                    selected: tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ],
              ),
            ),
            Expanded(
              child: switch (tabIds[tab]) {
                _SalesTab.overview => _Overview(
                  sales: sales,
                  period: period,
                  onExportCsv:
                      _exporting ||
                          !ref.watch(authControllerProvider).canExportReports
                      ? null
                      : _exportCsv,
                  onRefresh: () async {
                    ref.invalidate(salesReportProvider);
                    ref.invalidate(salesWindowTxnsProvider);
                    ref.invalidate(terminalsProvider);
                    await ref.read(salesReportProvider.future);
                  },
                  onRetry: () => ref.invalidate(salesReportProvider),
                  onGoTransactions: () => setState(() => _tab = 1),
                  onExport:
                      _exporting ||
                          !ref.watch(authControllerProvider).canExportReports
                      ? null
                      : _export,
                ),
                _SalesTab.transactions => const _Transactions(),
                _SalesTab.analytics => const _Analytics(),
                _SalesTab.paymentLinks => const _PaymentLinks(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

enum _SalesTab { overview, transactions, analytics, paymentLinks }

class _PlusMenu extends StatelessWidget {
  const _PlusMenu({
    required this.tooltip,
    required this.newSale,
    required this.newLink,
    required this.onNewSale,
    required this.onNewLink,
  });
  final String tooltip;
  final String newSale;
  final String? newLink;
  final VoidCallback onNewSale;
  final VoidCallback onNewLink;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      tooltip: tooltip,
      offset: const Offset(0, 52),
      color: AppColors.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (v) => v == 0 ? onNewSale() : onNewLink(),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 0,
          child: _MenuRow(icon: LucideIcons.printer, label: newSale),
        ),
        if (newLink != null)
          PopupMenuItem(
            value: 1,
            child: _MenuRow(icon: LucideIcons.link, label: newLink!),
          ),
      ],
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(LucideIcons.plus, size: 22, color: Colors.white),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textBody),
        const SizedBox(width: 12),
        Text(label, style: AppText.body(size: 16, weight: FontWeight.w500)),
      ],
    );
  }
}

// ── Overview ────────────────────────────────────────────────────────────

class _Overview extends ConsumerWidget {
  const _Overview({
    required this.sales,
    required this.period,
    required this.onRefresh,
    required this.onRetry,
    required this.onGoTransactions,
    required this.onExport,
    required this.onExportCsv,
  });

  final AsyncValue<MerchantSalesReportResponse> sales;
  final String period;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onGoTransactions;
  final VoidCallback? onExport;
  final VoidCallback? onExportCsv;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final window = ref.watch(salesWindowTxnsProvider);
    final layout = ref.watch(overviewLayoutProvider);
    // The new backend reports fees in naira; the old one 100x too high.
    final reportFees = ref.watch(salesFiltersSupportedProvider);

    Widget card(OverviewCard c) => switch (c) {
      OverviewCard.gross => AsyncSlot<MerchantSalesReportResponse>(
        value: sales,
        loadingHeight: 300,
        onRetry: onRetry,
        data: (r) => _GrossSalesCard(
          r: r,
          window: window.asData?.value,
          reportFees: reportFees,
        ),
      ),
      OverviewCard.recent => AsyncSlot<SalesWindowTxns>(
        value: window,
        loadingHeight: 220,
        onRetry: () => ref.invalidate(salesWindowTxnsProvider),
        data: (w) => _RecentCard(txns: w.current, onSeeAll: onGoTransactions),
      ),
      OverviewCard.terminals => AsyncSlot<MerchantSalesReportResponse>(
        value: sales,
        loadingHeight: 160,
        data: (r) => _TerminalsCard(
          report: r,
          txns: window.asData?.value.current ?? const [],
          window:
              window.asData?.value.window ??
              SalesWindow.of(period, DateTime.now()),
        ),
      ),
      OverviewCard.feeSummary => AsyncSlot<SalesWindowTxns>(
        value: window,
        loadingHeight: 220,
        onRetry: () => ref.invalidate(salesWindowTxnsProvider),
        data: (w) => _FeeSummaryCard(
          data: w,
          // Too many sales to load: the report's breakdown covers them all.
          report: reportFees && !w.complete ? sales.asData?.value : null,
          onExport: onExportCsv,
        ),
      ),
      OverviewCard.breakdown => AsyncSlot<MerchantSalesReportResponse>(
        value: sales,
        loadingHeight: 160,
        data: (r) => _BreakdownCard(r: r),
      ),
      OverviewCard.busyTimes => AsyncSlot<SalesWindowTxns>(
        value: window,
        loadingHeight: 300,
        onRetry: () => ref.invalidate(salesWindowTxnsProvider),
        data: (w) => _BusyTimesCard(
          // Remount when the window changes so the toggle resets sensibly.
          key: ValueKey(w.window.period),
          data: w,
        ),
      ),
      OverviewCard.refunds => AsyncSlot<MerchantSalesReportResponse>(
        value: sales,
        loadingHeight: 120,
        data: (r) => _RefundsCard(r: r),
      ),
      OverviewCard.export => AsyncSlot<MerchantSalesReportResponse>(
        value: sales,
        loadingHeight: 120,
        data: (r) => _ExportCard(r: r, onExport: onExport),
      ),
    };

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const OfflineBanner(),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                const _PeriodChip(),
                const _TerminalChip(),
                const _CardChip(),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (final c in layout.visible) ...[
            card(c),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Center(
            child: OutlinedButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: AppColors.canvas,
                builder: (_) => const _CustomiseSheet(),
              ),
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                side: BorderSide(color: AppColors.border),
                backgroundColor: AppColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
              ),
              child: Text(
                l10n.salesCustomise,
                style: AppText.body(size: 15, weight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GrossSalesCard extends StatelessWidget {
  const _GrossSalesCard({
    required this.r,
    required this.window,
    this.reportFees = false,
  });
  final MerchantSalesReportResponse r;

  /// The report's fee totals are correct, so use them as they are.
  final bool reportFees;

  /// Transactions behind the chart; null while they load.
  final SalesWindowTxns? window;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final count = r.totalTransactionCount ?? 0;
    final hasRange =
        (r.startDate ?? '').isNotEmpty && (r.endDate ?? '').isNotEmpty;
    final range = hasRange
        ? l10n.salesRange(
            formatDateShort(r.startDate),
            formatDateShort(r.endDate),
          )
        : '';
    final delta = percentDelta(r.totalSales, r.previousPeriod?.totalSales);

    final w = window;
    // On the old backend the report's fee total is 100x too high; prefer
    // the per-transaction fees when every transaction in the window loaded.
    final fees = !reportFees && w != null && w.complete
        ? feeSummary(w.current).total
        : null;
    final feeTotal = fees?.fees ?? r.totalFees;
    final netTotal = fees == null
        ? r.netAmount
        : (r.totalSales ?? 0) - fees.fees;
    List<double> current = const [], previous = const [];
    var xLabels = const <String>[];
    if (w != null) {
      final period = w.window.period;
      current = bucketTotals(w.current, w.window.start, period);
      previous = bucketTotals(w.previous, w.window.previousStart, period);
      final fmt = switch (bucketUnit(period)) {
        BucketUnit.hour => DateFormat('ha', locale),
        BucketUnit.day => DateFormat('d MMM', locale),
        BucketUnit.month => DateFormat('MMM', locale),
      };
      String label(int i) => fmt.format(bucketStart(i, w.window.start, period));
      final n = current.length;
      xLabels = [label(0), if (n > 2) label(n ~/ 2), if (n > 1) label(n - 1)];
    }

    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wraps so the comparison pill drops below on narrow screens.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(l10n.salesGross.toUpperCase(), style: AppText.label()),
              if (r.previousPeriod != null)
                DeltaPill(delta: delta, label: (v) => l10n.salesVsPrevious(v))
              else
                Text(
                  l10n.salesTransactionsCount(count),
                  style: AppText.body(size: 13, color: AppColors.textTertiary),
                ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(r.totalSales),
              style: AppText.display(size: 28, height: 1),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            [
              l10n.salesTransactionsCount(count),
              if (range.isNotEmpty) range,
            ].join(' · '),
            style: AppText.body(size: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _MiniStat(label: l10n.salesNet, value: formatMoney(netTotal)),
              const SizedBox(width: 24),
              _MiniStat(
                label: l10n.salesFeesShort,
                value: formatMoney(feeTotal),
              ),
            ],
          ),
          if (current.isNotEmpty) ...[
            const SizedBox(height: 20),
            ComparisonBarChart(
              current: current,
              previous: previous,
              xLabels: xLabels,
              yFormat: formatMoneyCompact,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                ChartLegend(
                  color: AppColors.borderStrong,
                  label: l10n.salesPreviousPeriod,
                ),
                ChartLegend(
                  color: AppColors.primary,
                  label: l10n.salesCurrentPeriod,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppText.body(
            size: 13,
            weight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: AppText.money(size: 16)),
      ],
    );
  }
}

class _RefundsCard extends StatelessWidget {
  const _RefundsCard({required this.r});
  final MerchantSalesReportResponse r;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _BigStat(
              label: l10n.salesRefunds.toUpperCase(),
              value: '-${formatMoney(r.refunds?.amount)}',
              color: AppColors.danger,
              sub: l10n.salesCountItems(r.refunds?.count ?? 0),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _BigStat(
              label: l10n.salesChargebacks.toUpperCase(),
              value: formatMoney(r.chargebacks?.amount),
              color: AppColors.navy,
              sub: l10n.salesCountItems(r.chargebacks?.count ?? 0),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({
    required this.label,
    required this.value,
    required this.color,
    required this.sub,
  });
  final String label;
  final String value;
  final Color color;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label()),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppText.display(size: 20, color: color, height: 1),
          ),
        ),
        const SizedBox(height: 8),
        Text(sub, style: AppText.body(size: 13, color: AppColors.textTertiary)),
      ],
    );
  }
}

class _BreakdownCard extends StatefulWidget {
  const _BreakdownCard({required this.r});
  final MerchantSalesReportResponse r;

  @override
  State<_BreakdownCard> createState() => _BreakdownCardState();
}

class _BreakdownCardState extends State<_BreakdownCard> {
  int _mode = 0; // 0 card brands, 1 channels

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = widget.r;
    final total = (r.totalSales ?? 0).toDouble();
    final channels = r.channelBreakdown;
    // Terminals have their own "Sales per terminal" card.
    final modes = <String>[
      l10n.salesCardBrands,
      if (channels.length > 1) l10n.salesChannels,
    ];
    final mode = _mode.clamp(0, modes.length - 1);
    final modeLabel = modes[mode];

    final List<
      ({
        String? scheme,
        String abbr,
        String name,
        num? amount,
        int? count,
        Color color,
      })
    >
    rows;
    if (modeLabel == l10n.salesChannels) {
      rows =
          ([...channels]..sort(
                (a, b) => (b.totalAmount ?? 0).compareTo(a.totalAmount ?? 0),
              ))
              .map(
                (c) => (
                  scheme: null,
                  abbr: _channelAbbr(c.channel),
                  name: _channelName(c.channel, l10n),
                  amount: c.totalAmount,
                  count: c.transactionCount,
                  color: AppColors.textBody,
                ),
              )
              .toList();
    } else {
      rows =
          ([...r.cardSchemeBreakdown]
                ..sort((a, b) => (b.amount ?? 0).compareTo(a.amount ?? 0)))
              .map(
                (c) => (
                  scheme: c.cardScheme,
                  abbr: schemeAbbr(c.cardScheme),
                  name: schemeName(c.cardScheme, l10n),
                  amount: c.amount,
                  count: c.transactionCount,
                  color: _brandColor(c.cardScheme),
                ),
              )
              .toList();
    }

    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.salesBreakdown.toUpperCase(), style: AppText.label()),
          const SizedBox(height: 12),
          PillTabs(
            scrollable: true,
            items: modes,
            selected: mode,
            onChanged: (i) => setState(() => _mode = i),
            activeColor: AppColors.primary,
            inactiveColor: AppColors.canvas,
            inactiveTextColor: AppColors.textBody,
          ),
          const SizedBox(height: 6),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                l10n.salesNoCardTransactions,
                style: AppText.body(size: 14, color: AppColors.textTertiary),
              ),
            )
          else
            for (var i = 0; i < rows.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    if (rows[i].scheme != null)
                      CardBrandLogo(scheme: rows[i].scheme, size: 40)
                    else
                      InitialsTile(
                        text: rows[i].abbr,
                        foreground: rows[i].color,
                        fontSize: 11,
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows[i].name,
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: total == 0
                                  ? 0
                                  : ((rows[i].amount ?? 0) / total)
                                        .clamp(0, 1)
                                        .toDouble(),
                              minHeight: 4,
                              backgroundColor: AppColors.canvas,
                              valueColor: AlwaysStoppedAnimation(rows[i].color),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatMoney(rows[i].amount),
                          style: AppText.money(size: 15),
                        ),
                        Text(
                          total == 0
                              ? l10n.settlementTxns(rows[i].count ?? 0)
                              : '${((rows[i].amount ?? 0) / total * 100).toStringAsFixed(1)}%',
                          style: AppText.body(
                            size: 13,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (i != rows.length - 1) Divider(color: AppColors.divider),
            ],
        ],
      ),
    );
  }

  Color _brandColor(String? scheme) {
    final s = (scheme ?? '').toUpperCase();
    if (s.startsWith('MASTER')) return AppColors.mastercard;
    if (s.startsWith('VISA')) return AppColors.visa;
    if (s.startsWith('VERVE')) return AppColors.primary;
    return AppColors.textBody;
  }

  String _channelAbbr(String? c) => switch ((c ?? '').toUpperCase()) {
    'POS' => 'POS',
    'LINK' => 'LNK',
    'TAP' => 'TAP',
    _ => '··',
  };

  String _channelName(String? c, AppLocalizations l10n) =>
      switch ((c ?? '').toUpperCase()) {
        'POS' => l10n.channelPos,
        'LINK' => l10n.channelLink,
        'TAP' => l10n.channelTap,
        _ => c ?? l10n.salesOther,
      };
}

class _ExportCard extends StatelessWidget {
  const _ExportCard({required this.r, required this.onExport});
  final MerchantSalesReportResponse r;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.salesReportSummary,
            style: AppText.body(size: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            formatMoney(r.netAmount),
            style: AppText.display(size: 22, height: 1),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.salesNetSettled(r.businessName ?? r.merchantName ?? ''),
            style: AppText.body(size: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          Material(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onExport,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.fileDown,
                      size: 16,
                      color: onExport == null
                          ? AppColors.textTertiary
                          : AppColors.textBody,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.salesExport,
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w600,
                        color: onExport == null
                            ? AppColors.textTertiary
                            : AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Transactions ────────────────────────────────────────────────────────

class _Transactions extends ConsumerStatefulWidget {
  const _Transactions();

  @override
  ConsumerState<_Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends ConsumerState<_Transactions> {
  static const _statuses = [null, 'APPROVED', 'FAILED', 'REVERSED', 'REFUNDED'];
  int _status = 0;
  DateWindow _window = const DateWindow.days(7);
  String _search = '';

  TransactionFilter get _filter {
    final digits = RegExp(r'^\d{4}$').hasMatch(_search);
    return (
      status: _statuses[_status],
      last4: digits ? _search : null,
      start: _window.from,
      end: _window.to,
      tids: tidsKey(ref.watch(salesTerminalFilterProvider)),
      schemes: ref.watch(salesFiltersSupportedProvider)
          ? tidsKey(ref.watch(salesCardSchemeFilterProvider))
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filter = _filter;
    final digits = filter.last4 != null;
    final txns = ref.watch(transactionsListProvider(filter));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(transactionsListProvider(filter));
        await ref.read(transactionsListProvider(filter).future);
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 400) {
            ref.read(transactionsListProvider(filter).notifier).loadMore();
          }
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextField(
              onChanged: (v) => setState(() => _search = v.trim()),
              keyboardType: TextInputType.text,
              style: AppText.body(size: 15),
              decoration: InputDecoration(
                hintText: l10n.salesSearchLast4,
                hintStyle: AppText.body(
                  size: 15,
                  color: AppColors.textTertiary,
                ),
                prefixIcon: Icon(
                  LucideIcons.search,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            DateWindowChips(
              value: _window,
              presetLabels: [
                l10n.salesWindow7,
                l10n.salesWindow30,
                l10n.salesWindow90,
              ],
              customLabel: l10n.customRange,
              onChanged: (w) => setState(() => _window = w),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  PillTabs(
                    inactiveColor: AppColors.surface,
                    inactiveTextColor: AppColors.textBody,
                    items: [
                      l10n.filterAll,
                      l10n.filterApproved,
                      l10n.filterDeclined,
                      l10n.filterReversed,
                      l10n.filterRefunded,
                    ],
                    selected: _status,
                    onChanged: (i) => setState(() => _status = i),
                  ),
                  const _TerminalChip(),
                  const _CardChip(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AsyncSlot<Paged<TransactionResponse>>(
              value: txns,
              loadingHeight: 220,
              onRetry: () => ref.invalidate(transactionsListProvider(filter)),
              data: (paged) {
                var items = paged.items;
                if (_search.isNotEmpty && !digits) {
                  final q = _search.toLowerCase();
                  items = items
                      .where(
                        (t) =>
                            (t.reference ?? '').toLowerCase().contains(q) ||
                            (t.tid ?? '').toLowerCase().contains(q),
                      )
                      .toList();
                }
                if (items.isEmpty) {
                  return EmptyState(
                    icon: LucideIcons.receipt,
                    title: l10n.salesNoTransactions,
                    subtitle: l10n.salesNoTransactionsHint,
                  );
                }
                final groups = <String, List<TransactionResponse>>{};
                for (final t in items) {
                  final local = DateTime.tryParse(
                    t.transactionDate ?? '',
                  )?.toLocal();
                  final day = local == null
                      ? ''
                      : local.toIso8601String().split('T').first;
                  groups.putIfAbsent(day, () => []).add(t);
                }
                final days = groups.keys.toList()
                  ..sort((a, b) => b.compareTo(a));
                num approvedTotal(List<TransactionResponse> list) => list
                    .where((t) => (t.status ?? '').toUpperCase() == 'APPROVED')
                    .fold<num>(0, (a, t) => a + (t.amount ?? 0));
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.salesTransactionsSummary(
                              paged.total ?? items.length,
                              formatMoney(approvedTotal(items)),
                            ),
                            style: AppText.body(
                              size: 13,
                              weight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (paged.total != null &&
                              paged.total! > items.length)
                            Text(
                              l10n.listShowing(items.length, paged.total!),
                              style: AppText.body(
                                size: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    for (final d in days) ...[
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatDayLabel(d),
                              style: AppText.body(
                                size: 13,
                                weight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              l10n.dayTotal(
                                groups[d]!.length,
                                formatMoney(approvedTotal(groups[d]!)),
                              ),
                              style: AppText.body(
                                size: 12,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListCard(
                        children: [
                          for (final t in groups[d]!)
                            _TxnRow(
                              t: t,
                              onTap: () => showReceiptSheet(context, t),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                    ],
                    LoadMoreFooter(
                      loading: paged.loadingMore,
                      hasMore: paged.hasMore,
                      endLabel: l10n.listEnd,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TxnRow extends ConsumerWidget {
  const _TxnRow({required this.t, required this.onTap, this.withDate = false});
  final TransactionResponse t;
  final VoidCallback onTap;

  /// Show the date as well as the time (rows outside a day group).
  final bool withDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final style = transactionStyle(t, l10n);
    final d = DateTime.tryParse(t.transactionDate ?? '');
    final title = (t.maskedPan ?? '').isNotEmpty
        ? l10n.cardLabel(cardDescription(t, l10n), last4(t.maskedPan))
        : style.title;
    final tid = t.tid ?? '';
    final terminals = ref.watch(terminalsProvider).asData?.value ?? const [];
    final label = tid.isEmpty
        ? ''
        : (terminals
                  .where((x) => x.tid == tid)
                  .map((x) => x.label ?? '')
                  .firstOrNull ??
              '');
    final subtitle = [
      if (d != null)
        withDate
            ? '${formatDateShort(d.toLocal().toIso8601String())}, ${formatTime(d)}'
            : formatTime(d),
      if (label.isNotEmpty) label else if (tid.isNotEmpty) l10n.tidLabel(tid),
      if (!withDate && (t.cardBank ?? '').isNotEmpty) t.cardBank!,
    ].join(' · ');
    return ListRow(
      onTap: onTap,
      chevron: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          CardBrandLogo(scheme: t.scheme, size: 44),
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: switch (style.tone) {
                  PillTone.success => AppColors.primary,
                  PillTone.reversed => AppColors.reversed,
                  _ => AppColors.danger,
                },
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 1.5),
              ),
              child: Icon(
                style.tone == PillTone.success ? LucideIcons.check : style.icon,
                size: 9,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      title: title,
      subtitle: subtitle,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatMoney(t.amount),
            style: AppText.money(
              size: 15,
              color: style.muted ? AppColors.textTertiary : AppColors.navy,
              decoration: style.muted ? TextDecoration.lineThrough : null,
            ),
          ),
          if (style.tone != PillTone.success) ...[
            const SizedBox(height: 4),
            StatusPill(label: style.statusLabel, tone: style.tone),
          ],
        ],
      ),
    );
  }
}

// ── Payment links ───────────────────────────────────────────────────────

class _PaymentLinks extends StatelessWidget {
  const _PaymentLinks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        EmptyState(
          icon: LucideIcons.link,
          title: l10n.salesNoPaymentLinks,
          subtitle: l10n.salesNoPaymentLinksHint,
        ),
      ],
    );
  }
}
