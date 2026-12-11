part of 'reports_screen.dart';

// ── Layout persistence ──────────────────────────────────────────────────

/// Order and visibility of the overview cards, kept on this device.
class OverviewLayoutController extends Notifier<OverviewLayout> {
  static const _key = 'sales.overview.layout.v1';

  @override
  OverviewLayout build() {
    _load();
    return OverviewLayout.defaults;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) state = OverviewLayout.decode(raw);
    } catch (_) {
      // No storage (tests, private mode): keep the default layout.
    }
  }

  Future<void> save(OverviewLayout layout) async {
    state = layout;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (layout.isDefault) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, layout.encode());
      }
    } catch (_) {}
  }
}

final overviewLayoutProvider =
    NotifierProvider<OverviewLayoutController, OverviewLayout>(
      OverviewLayoutController.new,
    );

// ── Filter chips ────────────────────────────────────────────────────────

/// Pill used in the filter row: filled when active, with an optional count
/// badge and a dropdown chevron.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.badge,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.onNavy : AppColors.textBody;
    return Material(
      color: active ? AppColors.navy : AppColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.body(
                  size: 14,
                  weight: active ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
              if (badge != null && badge! > 0) ...[
                const SizedBox(width: 6),
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  height: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$badge',
                    style: AppText.body(
                      size: 12,
                      weight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              Icon(
                LucideIcons.chevronDown,
                size: 14,
                color: fg.withValues(alpha: 0.7),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Period dropdown chip for the overview filter row.
/// Label for a sales period: a preset name, or the picked range.
String salesPeriodLabel(String period, AppLocalizations l10n) {
  final c = parseCustomPeriod(period);
  if (c != null) return formatRangeShort(c.start, c.end);
  return switch (period) {
    'DAILY' => l10n.periodToday,
    'MONTHLY' => l10n.periodLastMonth,
    'YEARLY' => l10n.periodLastYear,
    _ => l10n.periodLastWeek,
  };
}

/// Period picker shared by Overview and Analytics: the presets, plus
/// "Custom range…" which opens the calendar.
class _PeriodChip extends ConsumerWidget {
  const _PeriodChip();

  static const _presets = ['DAILY', 'WEEKLY', 'MONTHLY', 'YEARLY'];
  static const _custom = '__custom__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(salesPeriodProvider);
    final custom = parseCustomPeriod(period);

    Future<void> onSelected(String value) async {
      if (value != _custom) {
        ref.read(salesPeriodProvider.notifier).set(value);
        return;
      }
      final range = await pickDateRange(
        context,
        initial: custom == null
            ? null
            : DateTimeRange(start: custom.start, end: custom.end),
      );
      if (range == null) return;
      ref
          .read(salesPeriodProvider.notifier)
          .set(customSalesPeriod(range.start, range.end));
    }

    PopupMenuItem<String> item(String value, String label, bool selected) =>
        PopupMenuItem(
          value: value,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppText.body(
                    size: 15,
                    weight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (selected)
                Icon(LucideIcons.check, size: 16, color: AppColors.primary),
            ],
          ),
        );

    return PopupMenuButton<String>(
      onSelected: onSelected,
      color: AppColors.surface,
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      itemBuilder: (_) => [
        for (final p in _presets)
          item(p, salesPeriodLabel(p, l10n), p == period),
        const PopupMenuDivider(),
        item(
          _custom,
          custom == null
              ? '${l10n.customRange}…'
              : formatRangeShort(custom.start, custom.end),
          custom != null,
        ),
      ],
      // The menu button handles the tap, so the chip itself does nothing.
      child: IgnorePointer(
        child: _FilterChip(
          label: salesPeriodLabel(period, l10n),
          active: true,
          onTap: () {},
        ),
      ),
    );
  }
}

/// Terminal filter chip; hidden when the merchant has fewer than two
/// terminals or the list can't be loaded (e.g. a cashier's scoped view).
class _TerminalChip extends ConsumerWidget {
  const _TerminalChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final terminals = ref.watch(terminalsProvider).asData?.value ?? const [];
    final selected = ref.watch(salesTerminalFilterProvider);
    if (terminals.length < 2 && selected.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: _FilterChip(
        label: l10n.salesFilterTerminal,
        active: selected.isNotEmpty,
        badge: selected.length,
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: AppColors.canvas,
          builder: (_) => const _TerminalFilterSheet(),
        ),
      ),
    );
  }
}

/// Card-brand filter chip; only shown when the backend can filter by card
/// scheme (`salesFilters`).
class _CardChip extends ConsumerWidget {
  const _CardChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (!ref.watch(salesFiltersSupportedProvider)) {
      return const SizedBox.shrink();
    }
    final selected = ref.watch(salesCardSchemeFilterProvider);
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: _FilterChip(
        label: l10n.salesFilterCard,
        active: selected.isNotEmpty,
        badge: selected.length,
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          backgroundColor: AppColors.canvas,
          builder: (_) => const _CardFilterSheet(),
        ),
      ),
    );
  }
}

/// Schemes offered in the card filter: the common ones, plus any seen in
/// the current report or already selected.
const _knownSchemes = ['VISA', 'MASTERCARD', 'VERVE', 'AMEX'];

class _CardFilterSheet extends ConsumerStatefulWidget {
  const _CardFilterSheet();

  @override
  ConsumerState<_CardFilterSheet> createState() => _CardFilterSheetState();
}

class _CardFilterSheetState extends ConsumerState<_CardFilterSheet> {
  late Set<String> _picked = {...ref.read(salesCardSchemeFilterProvider)};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final seen =
        ref
            .watch(salesReportProvider)
            .asData
            ?.value
            .cardSchemeBreakdown
            .map((c) => (c.cardScheme ?? '').toUpperCase())
            .where((c) => c.isNotEmpty && c != 'UNKNOWN') ??
        const <String>[];
    final options = {..._knownSchemes, ...seen, ..._picked}.toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              RoundIconButton(
                icon: LucideIcons.x,
                semanticLabel: l10n.commonClose,
                onTap: () => Navigator.of(context).pop(),
              ),
              const Spacer(),
              TextButton(
                onPressed: _picked.isEmpty
                    ? null
                    : () => setState(() => _picked = {}),
                child: Text(l10n.commonReset),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l10n.salesFilterCardTitle, style: AppText.display(size: 26)),
          const SizedBox(height: 14),
          Flexible(
            child: SingleChildScrollView(
              child: ListCard(
                children: [
                  for (final scheme in options)
                    ListRow(
                      onTap: () => setState(
                        () => _picked.contains(scheme)
                            ? _picked.remove(scheme)
                            : _picked.add(scheme),
                      ),
                      chevron: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      leading: CardBrandLogo(scheme: scheme, size: 40),
                      title: schemeName(scheme, l10n),
                      trailing: _Checkbox(checked: _picked.contains(scheme)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ref.read(salesCardSchemeFilterProvider.notifier).set(_picked);
                Navigator.of(context).pop();
              },
              child: Text(l10n.commonConfirm),
            ),
          ),
        ],
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  const _Checkbox({required this.checked});
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: checked,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: checked ? AppColors.navy : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: checked ? AppColors.navy : AppColors.borderStrong,
            width: 1.5,
          ),
        ),
        child: checked
            ? Icon(LucideIcons.check, size: 16, color: AppColors.onNavy)
            : null,
      ),
    );
  }
}

/// Display name for a terminal: its label, then the report's location,
/// then "Terminal" plus its TID.
String _terminalName(
  String tid,
  Map<String, TerminalResponse> byTid,
  AppLocalizations l10n, {
  String? location,
}) {
  final label = byTid[tid]?.label ?? '';
  if (label.isNotEmpty) return label;
  if ((location ?? '').isNotEmpty) return location!;
  return l10n.terminalLabel(tid);
}

class _TerminalFilterSheet extends ConsumerStatefulWidget {
  const _TerminalFilterSheet();

  @override
  ConsumerState<_TerminalFilterSheet> createState() =>
      _TerminalFilterSheetState();
}

class _TerminalFilterSheetState extends ConsumerState<_TerminalFilterSheet> {
  late Set<String> _picked = {...ref.read(salesTerminalFilterProvider)};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final terminals = ref.watch(terminalsProvider);
    final height = MediaQuery.sizeOf(context).height * 0.85;

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: LucideIcons.x,
                  semanticLabel: l10n.commonClose,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _picked.isEmpty
                      ? null
                      : () => setState(() => _picked = {}),
                  child: Text(l10n.commonReset),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.salesFilterTerminalTitle,
              style: AppText.display(size: 26),
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              style: AppText.body(size: 15),
              decoration: InputDecoration(
                hintText: l10n.salesFilterTerminalSearch,
                fillColor: AppColors.surfaceAlt,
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
            const SizedBox(height: 14),
            Expanded(
              child: AsyncSlot<List<TerminalResponse>>(
                value: terminals,
                loadingHeight: 200,
                onRetry: () => ref.invalidate(terminalsProvider),
                data: (all) {
                  final list = all.where((t) {
                    if (_query.isEmpty) return true;
                    return (t.label ?? '').toLowerCase().contains(_query) ||
                        (t.tid ?? '').toLowerCase().contains(_query) ||
                        (t.serialNumber ?? '').toLowerCase().contains(_query);
                  }).toList();
                  if (list.isEmpty) {
                    return EmptyState(
                      icon: LucideIcons.search,
                      title: l10n.salesFilterNoMatch,
                    );
                  }
                  return SingleChildScrollView(
                    child: ListCard(
                      children: [
                        for (final t in list)
                          _TerminalPickRow(
                            terminal: t,
                            checked: _picked.contains(t.tid),
                            onTap: () => setState(() {
                              final tid = t.tid ?? '';
                              if (tid.isEmpty) return;
                              _picked.contains(tid)
                                  ? _picked.remove(tid)
                                  : _picked.add(tid);
                            }),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(salesTerminalFilterProvider.notifier).set(_picked);
                  Navigator.of(context).pop();
                },
                child: Text(l10n.commonConfirm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TerminalPickRow extends StatelessWidget {
  const _TerminalPickRow({
    required this.terminal,
    required this.checked,
    required this.onTap,
  });
  final TerminalResponse terminal;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tid = terminal.tid ?? '';
    final label = terminal.label ?? '';
    final title = label.isNotEmpty ? label : l10n.terminalLabel(tid);
    return ListRow(
      onTap: onTap,
      chevron: false,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      leading: InitialsTile(text: label.isNotEmpty ? initialsOf(label) : 'POS'),
      title: title,
      subtitle: [
        if (label.isNotEmpty) l10n.tidLabel(tid),
        if ((terminal.model ?? '').isNotEmpty) terminal.model!,
      ].join(' · '),
      trailing: _Checkbox(checked: checked),
    );
  }
}

// ── Cards ───────────────────────────────────────────────────────────────

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text, {this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(text.toUpperCase(), style: AppText.label())),
        ?trailing,
      ],
    );
  }
}

/// The three latest transactions in the window, with a link to the
/// Transactions tab.
class _RecentCard extends StatelessWidget {
  const _RecentCard({required this.txns, required this.onSeeAll});
  final List<TransactionResponse> txns;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final latest = latestTransactions(txns, 3);
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _CardTitle(l10n.salesLastTransactions),
          ),
          const SizedBox(height: 4),
          if (latest.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Text(
                l10n.salesNoRecent,
                style: AppText.body(size: 14, color: AppColors.textTertiary),
              ),
            )
          else
            for (var i = 0; i < latest.length; i++) ...[
              _TxnRow(
                t: latest[i],
                withDate: true,
                onTap: () => showReceiptSheet(context, latest[i]),
              ),
              if (i != latest.length - 1)
                Divider(
                  height: 1,
                  indent: 14,
                  endIndent: 14,
                  color: AppColors.divider,
                ),
            ],
          TextButton(
            onPressed: onSeeAll,
            child: Text(
              l10n.salesGoToTransactions,
              style: AppText.body(size: 15, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sales per terminal with a sparkline of the window, busiest first.
/// Terminals in the filter (or all of them) show even with no sales.
class _TerminalsCard extends ConsumerWidget {
  const _TerminalsCard({
    required this.report,
    required this.txns,
    required this.window,
  });
  final MerchantSalesReportResponse report;
  final List<TransactionResponse> txns;
  final SalesWindow window;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final terminals = ref.watch(terminalsProvider).asData?.value ?? const [];
    final filter = ref.watch(salesTerminalFilterProvider);
    final byTid = {
      for (final t in terminals)
        if ((t.tid ?? '').isNotEmpty) t.tid!: t,
    };
    final series = bucketTotalsByTid(txns, window.start, window.period);

    final rows = <String, ({num amount, int count, String? location})>{};
    for (final t in report.terminalBreakdown) {
      final tid = t.tid ?? '';
      if (tid.isEmpty) continue;
      rows[tid] = (
        amount: t.totalSales ?? 0,
        count: t.transactionCount ?? 0,
        location: t.terminalLocation,
      );
    }
    for (final tid in filter.isNotEmpty ? filter : byTid.keys) {
      rows.putIfAbsent(tid, () => (amount: 0, count: 0, location: null));
    }
    final ordered = rows.entries.toList()
      ..sort((a, b) => b.value.amount.compareTo(a.value.amount));
    if (ordered.isEmpty) return const SizedBox.shrink();

    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.salesPerTerminal),
          const SizedBox(height: 6),
          for (var i = 0; i < ordered.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _terminalName(
                            ordered[i].key,
                            byTid,
                            l10n,
                            location: ordered[i].value.location,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(
                            size: 15,
                            weight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.salesTransactionsCount(ordered[i].value.count),
                          style: AppText.body(
                            size: 13,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 72,
                    child: Sparkline(
                      values:
                          series[ordered[i].key] ??
                          List<double>.filled(bucketCount(window.period), 0),
                      height: 30,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        formatMoney(ordered[i].value.amount),
                        style: AppText.money(size: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (i != ordered.length - 1) Divider(color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

/// Fees per card scheme for the window, with the effective rate and a CSV
/// export for an accountant. Built from transactions, which carry each
/// sale's fee.
class _FeeSummaryCard extends StatelessWidget {
  const _FeeSummaryCard({
    required this.data,
    required this.onExport,
    this.report,
  });
  final SalesWindowTxns data;

  /// When set, the table comes from this report instead of [data]
  /// (used when the window has more sales than the app loads).
  final MerchantSalesReportResponse? report;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = report;
    final f = r != null ? feeSummaryFromReport(r) : feeSummary(data.current);
    final head = AppText.label();
    final cell = AppText.body(size: 14);
    String pct(double v) => '${v.toStringAsFixed(2)}%';

    TableRow row(List<String> cells, {TextStyle? style, bool first = false}) =>
        TableRow(
          children: [
            for (var i = 0; i < cells.length; i++)
              Padding(
                padding: EdgeInsets.only(top: first ? 0 : 10),
                // Money is shown exactly; shrink to fit rather than cut it.
                child: i == 0
                    ? Text(
                        cells[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style ?? cell,
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          cells[i],
                          maxLines: 1,
                          style: style ?? cell,
                        ),
                      ),
              ),
          ],
        );

    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.salesFeeSummary),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(f.total.fees),
              style: AppText.display(size: 28, height: 1),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            [
              l10n.salesFeeEffectiveRate(pct(f.total.rate)),
              l10n.salesTransactionsCount(f.total.count),
            ].join(' · '),
            style: AppText.body(size: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 14),
          if (f.rows.isEmpty)
            Text(
              l10n.salesFeeNoSales,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(1.2),
                  1: FlexColumnWidth(1.3),
                  2: FlexColumnWidth(1.1),
                  3: FlexColumnWidth(1.3),
                },
                children: [
                  row(
                    [
                      l10n.salesFeeColCard.toUpperCase(),
                      l10n.salesFeeColGross.toUpperCase(),
                      l10n.salesFeeColFees.toUpperCase(),
                      l10n.salesFeeColNet.toUpperCase(),
                    ],
                    style: head,
                    first: true,
                  ),
                  for (final r in f.rows)
                    row([
                      schemeName(r.scheme == 'OTHER' ? null : r.scheme, l10n),
                      formatMoney(r.gross),
                      formatMoney(r.fees),
                      formatMoney(r.net),
                    ]),
                  if (f.rows.length > 1)
                    row([
                      l10n.salesFeeTotal,
                      formatMoney(f.total.gross),
                      formatMoney(f.total.fees),
                      formatMoney(f.total.net),
                    ], style: AppText.body(size: 14, weight: FontWeight.w600)),
                ],
              ),
            ),
          if (!data.complete && r == null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.salesFeePartial(formatNumber(data.current.length)),
              style: AppText.body(size: 12, color: AppColors.textTertiary),
            ),
          ],
          const SizedBox(height: 14),
          Material(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: f.rows.isEmpty ? null : onExport,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.download,
                      size: 16,
                      color: onExport == null || f.rows.isEmpty
                          ? AppColors.textTertiary
                          : AppColors.textBody,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.salesExportAccountant,
                      style: AppText.body(
                        size: 15,
                        weight: FontWeight.w600,
                        color: onExport == null || f.rows.isEmpty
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

/// Average sales per weekday or hour, current period against the previous
/// one, headed by the busiest slot.
class _BusyTimesCard extends StatefulWidget {
  const _BusyTimesCard({super.key, required this.data});
  final SalesWindowTxns data;

  @override
  State<_BusyTimesCard> createState() => _BusyTimesCardState();
}

class _BusyTimesCardState extends State<_BusyTimesCard> {
  // A single day has no weekday pattern, so it opens on hours.
  late bool _hourly = widget.data.window.days < 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final d = widget.data;
    final busy = _hourly
        ? busyByHour(current: d.current, previous: d.previous, window: d.window)
        : busyByWeekday(
            current: d.current,
            previous: d.previous,
            window: d.window,
          );
    final hourFmt = DateFormat('ha', locale);
    final dayFmt = DateFormat('EEEE', locale);
    final shortDay = DateFormat('E', locale);
    // 5 Jan 2026 is a Monday.
    DateTime weekday(int i) => DateTime(2026, 1, 5 + i);
    DateTime hour(int h) => DateTime(2026, 1, 5, h);
    final headline = busy.peak == null
        ? l10n.commonDash
        : _hourly
        ? '${hourFmt.format(hour(busy.peak!))} – ${hourFmt.format(hour(busy.peak!).add(const Duration(hours: 1)))}'
        : dayFmt.format(weekday(busy.peak!));

    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(
            l10n.salesBusyTimes,
            trailing: SizedBox(
              width: 168,
              child: SegmentedControl(
                items: [l10n.salesHourly, l10n.salesDaily],
                selected: _hourly ? 0 : 1,
                onChanged: (i) => setState(() => _hourly = i == 0),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(headline, style: AppText.display(size: 26, height: 1.1)),
          const SizedBox(height: 4),
          Text(
            busy.isEmpty
                ? l10n.salesBusyNoData
                : _hourly
                ? l10n.salesBusyPerHour
                : l10n.salesBusyPerDay,
            style: AppText.body(size: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          ComparisonBarChart(
            current: busy.current,
            previous: busy.previous,
            highlight: busy.peak,
            yFormat: formatMoneyCompact,
            xLabels: _hourly
                ? [
                    for (final h in const [0, 6, 12, 18, 23])
                      hourFmt.format(hour(h)).toLowerCase(),
                  ]
                : [for (var i = 0; i < 7; i++) shortDay.format(weekday(i))],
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
      ),
    );
  }
}

// ── Customise sheet ─────────────────────────────────────────────────────

String _cardName(OverviewCard c, AppLocalizations l10n) => switch (c) {
  OverviewCard.gross => l10n.salesGross,
  OverviewCard.recent => l10n.salesLastTransactions,
  OverviewCard.terminals => l10n.salesPerTerminal,
  OverviewCard.feeSummary => l10n.salesFeeSummary,
  OverviewCard.breakdown => l10n.salesBreakdown,
  OverviewCard.busyTimes => l10n.salesBusyTimes,
  OverviewCard.refunds => l10n.salesCardRefunds,
  OverviewCard.export => l10n.salesExportFeature,
};

class _CustomiseSheet extends ConsumerStatefulWidget {
  const _CustomiseSheet();

  @override
  ConsumerState<_CustomiseSheet> createState() => _CustomiseSheetState();
}

class _CustomiseSheetState extends ConsumerState<_CustomiseSheet> {
  late OverviewLayout _layout = ref.read(overviewLayoutProvider);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = _layout.order;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.85,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RoundIconButton(
                  icon: LucideIcons.x,
                  semanticLabel: l10n.commonClose,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _layout.isDefault
                      ? null
                      : () => setState(() => _layout = OverviewLayout.defaults),
                  child: Text(l10n.salesCustomiseRestore),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(l10n.salesCustomise, style: AppText.display(size: 26)),
            const SizedBox(height: 4),
            Text(
              l10n.salesCustomiseHint,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ReorderableListView.builder(
                buildDefaultDragHandles: false,
                itemCount: order.length,
                onReorder: (from, to) => setState(() {
                  final next = [...order];
                  final c = next.removeAt(from);
                  next.insert(to > from ? to - 1 : to, c);
                  _layout = _layout.copyWith(order: next);
                }),
                itemBuilder: (_, i) {
                  final c = order[i];
                  final pinned = OverviewLayout.pinned.contains(c);
                  final shown = !_layout.hidden.contains(c);
                  return Padding(
                    key: ValueKey(c),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SurfaceCard(
                      radius: 14,
                      padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                      child: Row(
                        children: [
                          ReorderableDragStartListener(
                            index: i,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Icon(
                                LucideIcons.gripVertical,
                                size: 18,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              _cardName(c, l10n),
                              style: AppText.body(
                                size: 15,
                                weight: FontWeight.w500,
                                color: shown
                                    ? AppColors.navy
                                    : AppColors.textTertiary,
                              ),
                            ),
                          ),
                          Switch.adaptive(
                            value: shown,
                            onChanged: pinned
                                ? null
                                : (v) => setState(() {
                                    final hidden = {..._layout.hidden};
                                    v ? hidden.remove(c) : hidden.add(c);
                                    _layout = _layout.copyWith(hidden: hidden);
                                  }),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(overviewLayoutProvider.notifier).save(_layout);
                  Navigator.of(context).pop();
                },
                child: Text(l10n.commonSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
