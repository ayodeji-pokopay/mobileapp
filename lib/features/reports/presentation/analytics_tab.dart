part of 'reports_screen.dart';

// ── Analytics ───────────────────────────────────────────────────────────
//
// Card analytics for the Sales period: approval rate overall, by card
// brand and by issuing bank, how cards were read and PINs checked, and
// why sales were declined. Backed by /merchant/reports/transactions/by-*.

class _Analytics extends ConsumerWidget {
  const _Analytics();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final analytics = ref.watch(cardAnalyticsProvider);
    final admin = ref.watch(
      authControllerProvider.select((a) => a.isPlatformAdmin),
    );
    final platform = admin ? ref.watch(platformAnalyticsProvider) : null;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(cardAnalyticsProvider);
        ref.invalidate(platformAnalyticsProvider);
        await ref.read(cardAnalyticsProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const OfflineBanner(),
          Row(
            children: [
              const _PeriodChip(),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.analyticsAllTerminals,
                  maxLines: 2,
                  style: AppText.body(size: 13, color: AppColors.textTertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AsyncSlot<CardAnalytics>(
            value: analytics,
            loadingHeight: 320,
            onRetry: () => ref.invalidate(cardAnalyticsProvider),
            data: (a) => _AnalyticsBody(a: a),
          ),
          if (platform != null) ...[
            const SizedBox(height: 20),
            const _PlatformHeader(),
            const SizedBox(height: 12),
            AsyncSlot<PlatformAnalytics?>(
              value: platform,
              loadingHeight: 320,
              onRetry: () => ref.invalidate(platformAnalyticsProvider),
              data: (p) => p == null || p.isUnavailable
                  ? EmptyState(
                      icon: LucideIcons.chartPie,
                      title: l10n.analyticsPlatform,
                      subtitle: l10n.analyticsUnavailable,
                    )
                  : _PlatformBody(p: p),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  const _AnalyticsBody({required this.a});
  final CardAnalytics a;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (a.isUnavailable) {
      return EmptyState(
        icon: LucideIcons.chartPie,
        title: l10n.salesTabAnalytics,
        subtitle: l10n.analyticsUnavailable,
      );
    }
    final totals = a.totals;
    if (totals != null && totals.count == 0) {
      return EmptyState(
        icon: LucideIcons.chartPie,
        title: l10n.analyticsNoData,
      );
    }

    String entryLabel(String label) => switch (label) {
      'CONTACT_CHIP' => l10n.entryChip,
      'CONTACTLESS' => l10n.entryContactless,
      'MAGSTRIPE' => l10n.entryMagstripe,
      'FALLBACK' => l10n.entryFallback,
      'KEYED' => l10n.entryKeyed,
      'UNKNOWN' => l10n.analyticsNotRecorded,
      _ => label,
    };
    String pinLabel(String label) => switch (label) {
      'ONLINE_PIN' => l10n.pinOnline,
      'OFFLINE' => l10n.pinOffline,
      'UNKNOWN' => l10n.analyticsNotRecorded,
      _ => label,
    };
    String schemeLabel(String label) => label == 'UNKNOWN' || label.isEmpty
        ? l10n.salesOther
        : schemeName(label, l10n);

    final fallback = a.fallbackCount;
    final cards = <Widget>[
      if (totals != null) _ApprovalHeadline(totals: totals),
      if (a.schemes case final s?)
        _ApprovalBreakdownCard(
          title: l10n.analyticsByScheme,
          buckets: s,
          labelOf: schemeLabel,
        ),
      if (a.banks case final b?)
        _ApprovalBreakdownCard(
          title: l10n.analyticsByBank,
          buckets: b,
          labelOf: (l) => l == 'UNKNOWN' || l.isEmpty ? l10n.salesOther : l,
        ),
      if (a.declines case final d?) _DeclineGroupsCard(groups: d),
      if (a.entryModes case final e?)
        _ApprovalBreakdownCard(
          title: l10n.analyticsEntryMode,
          buckets: e,
          labelOf: entryLabel,
          footnote: fallback > 0
              ? l10n.analyticsFallbackHint(formatNumber(fallback))
              : null,
        ),
      if (a.onlineOffline case final o?)
        _ApprovalBreakdownCard(
          title: l10n.analyticsPinCheck,
          buckets: o,
          labelOf: pinLabel,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in cards) ...[c, const SizedBox(height: 12)],
      ],
    );
  }
}

class _ApprovalHeadline extends StatelessWidget {
  const _ApprovalHeadline({required this.totals});
  final ApprovalTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.analyticsApproval),
          const SizedBox(height: 10),
          Text(
            formatRatePct(totals.rate),
            style: AppText.display(size: 32, height: 1),
          ),
          const SizedBox(height: 6),
          Text(
            [
              l10n.analyticsApprovedOf(
                formatNumber(totals.approved),
                formatNumber(totals.count),
              ),
              formatMoney(totals.approvedAmount),
            ].join(' · '),
            style: AppText.body(size: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 12),
          _RateBar(rate: totals.rate),
        ],
      ),
    );
  }
}

/// Approval rate per label, one row each, busiest labels as sent.
class _ApprovalBreakdownCard extends StatelessWidget {
  const _ApprovalBreakdownCard({
    required this.title,
    required this.buckets,
    required this.labelOf,
    this.footnote,
  });

  final String title;
  final List<ApprovalBucket> buckets;
  final String Function(String label) labelOf;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = visibleBuckets(buckets);
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(title),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Text(
              l10n.analyticsNoData,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    labelOf(rows[i].label),
                    style: AppText.body(size: 15, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatRatePct(rows[i].approvalRate),
                  style: AppText.body(size: 15, weight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _RateBar(rate: rows[i].approvalRate),
            const SizedBox(height: 5),
            Text(
              [
                l10n.analyticsApprovedOf(
                  formatNumber(rows[i].approved),
                  formatNumber(rows[i].count),
                ),
                formatMoney(rows[i].approvedAmount),
              ].join(' · '),
              style: AppText.body(size: 12, color: AppColors.textTertiary),
            ),
          ],
          if (footnote != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    LucideIcons.triangleAlert,
                    size: 16,
                    color: AppColors.warningText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      footnote!,
                      style: AppText.body(
                        size: 13,
                        color: AppColors.warningText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeclineGroupsCard extends StatelessWidget {
  const _DeclineGroupsCard({required this.groups});
  final List<DeclineGroup> groups;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = visibleDeclines(groups);
    final total = rows.fold(0, (a, g) => a + g.count);
    String name(String g) => switch (g) {
      'ISSUER' => l10n.declineIssuer,
      'LIMIT' => l10n.declineLimit,
      'CARD' => l10n.declineCard,
      'VELOCITY' => l10n.declineVelocity,
      'FRAUD' => l10n.declineFraud,
      _ => l10n.declineOther,
    };
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.analyticsDeclines),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Text(
              l10n.analyticsNoDeclines,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    name(rows[i].group),
                    style: AppText.body(size: 14, weight: FontWeight.w500),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatNumber(rows[i].count),
                  style: AppText.body(size: 14, weight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _RateBar(
              rate: total == 0 ? 0 : rows[i].count / total * 100,
              color: AppColors.danger,
            ),
            if (rows[i].examples.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                l10n.analyticsDeclineCodes(rows[i].examples.join(', ')),
                style: AppText.body(size: 12, color: AppColors.textTertiary),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// A thin 0–100% bar.
class _RateBar extends StatelessWidget {
  const _RateBar({required this.rate, this.color});
  final double rate;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: LinearProgressIndicator(
          value: (rate / 100).clamp(0, 1).toDouble(),
          backgroundColor: AppColors.hairline,
          valueColor: AlwaysStoppedAnimation(color ?? AppColors.primary),
        ),
      ),
    );
  }
}

// ── Platform (ADMIN / SUPER_ADMIN) ──────────────────────────────────────

class _PlatformHeader extends StatelessWidget {
  const _PlatformHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.shieldCheck, size: 18, color: AppColors.info),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.analyticsPlatform,
                  style: AppText.body(size: 15, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.analyticsPlatformHint,
                  style: AppText.body(size: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformBody extends StatelessWidget {
  const _PlatformBody({required this.p});
  final PlatformAnalytics p;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String cvmLabel(String l) => switch (l) {
      'ONLINE_PIN' => l10n.cvmOnlinePin,
      'OFFLINE_PIN' => l10n.cvmOfflinePin,
      'SIGNATURE' => l10n.cvmSignature,
      'NO_CVM' => l10n.cvmNone,
      'UNKNOWN' => l10n.analyticsNotRecorded,
      _ => l,
    };
    String geoLabel(String l) => switch (l) {
      'DOMESTIC_NG' => l10n.geoDomestic,
      'INTERNATIONAL' => l10n.geoInternational,
      'UNKNOWN' => l10n.analyticsNotRecorded,
      _ => l,
    };
    final cards = <Widget>[
      if (p.fallback != null || p.reversal != null)
        _RiskRatesCard(fallback: p.fallback, reversal: p.reversal),
      if (p.latency case final l?) _LatencyCard(l: l),
      if (p.issuers case final i?) _IssuerLatencyCard(rows: i),
      if (p.declines case final d?) _DeclineGroupsCard(groups: d),
      if (p.repeatDeclines case final r?) _RepeatDeclinesCard(rows: r),
      if (p.cvm case final c?)
        _ApprovalBreakdownCard(
          title: l10n.analyticsByCvm,
          buckets: c,
          labelOf: cvmLabel,
        ),
      if (p.geography case final g?)
        _ApprovalBreakdownCard(
          title: l10n.analyticsByGeography,
          buckets: g,
          labelOf: geoLabel,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in cards) ...[c, const SizedBox(height: 12)],
      ],
    );
  }
}

class _RiskRatesCard extends StatelessWidget {
  const _RiskRatesCard({required this.fallback, required this.reversal});
  final RateStat? fallback;
  final RateStat? reversal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget stat(String label, RateStat r) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppText.body(size: 13, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 4),
          Text(formatRatePct(r.rate), style: AppText.display(size: 24)),
          const SizedBox(height: 2),
          Text(
            l10n.analyticsPartOf(formatNumber(r.part), formatNumber(r.total)),
            style: AppText.body(size: 12, color: AppColors.textTertiary),
          ),
        ],
      ),
    );
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.analyticsRiskRates),
          const SizedBox(height: 12),
          Row(
            children: [
              if (fallback case final f?) stat(l10n.analyticsFallbackRate, f),
              if (fallback != null && reversal != null)
                const SizedBox(width: 16),
              if (reversal case final r?) stat(l10n.analyticsReversalRate, r),
            ],
          ),
        ],
      ),
    );
  }
}

class _LatencyCard extends StatelessWidget {
  const _LatencyCard({required this.l});
  final LatencyStats l;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      ('p90', l.p90Ms),
      ('p95', l.p95Ms),
      ('p99', l.p99Ms),
      (l10n.latencyMax, l.maxMs),
    ];
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.analyticsSwitchSpeed),
          const SizedBox(height: 10),
          if (l.count == 0)
            Text(
              l10n.analyticsNoTimings,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            )
          else ...[
            Text(
              formatSeconds(l.p50Ms),
              style: AppText.display(size: 28, height: 1),
            ),
            const SizedBox(height: 4),
            Text(
              [
                l10n.latencyTypical,
                l10n.analyticsTimedCount(formatNumber(l.count)),
              ].join(' · '),
              style: AppText.body(size: 13, color: AppColors.textTertiary),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final (label, ms) in rows)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: AppText.body(
                            size: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatSeconds(ms),
                            style: AppText.body(
                              size: 15,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _IssuerLatencyCard extends StatelessWidget {
  const _IssuerLatencyCard({required this.rows});
  final List<IssuerLatency> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = rows.where((r) => r.count > 0).toList();
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.analyticsIssuerLatency),
          const SizedBox(height: 12),
          if (list.isEmpty)
            Text(
              l10n.analyticsNoTimings,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            ),
          for (var i = 0; i < list.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Text(
              list[i].bank.isEmpty ? l10n.salesOther : list[i].bank,
              style: AppText.body(size: 15, weight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.analyticsIssuerRow(
                formatNumber(list[i].count),
                formatSeconds(list[i].p50Ms),
                formatSeconds(list[i].p95Ms),
              ),
              style: AppText.body(size: 12, color: AppColors.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}

class _RepeatDeclinesCard extends StatelessWidget {
  const _RepeatDeclinesCard({required this.rows});
  final List<RepeatDecline> rows;

  /// Times come in UTC; Lagos is UTC+1 all year (no daylight saving).
  static String _wat(DateTime? t, String locale) => t == null
      ? '–'
      : DateFormat(
          'd MMM, HH:mm',
          locale,
        ).format(t.toUtc().add(const Duration(hours: 1)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return SurfaceCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(l10n.analyticsRepeatDeclines),
          const SizedBox(height: 12),
          if (rows.isEmpty)
            Text(
              l10n.analyticsNoRepeatDeclines,
              style: AppText.body(size: 14, color: AppColors.textTertiary),
            ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].panMasked,
                    style: AppText.body(
                      size: 14,
                      weight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                Text(
                  formatNumber(rows[i].count),
                  style: AppText.body(
                    size: 14,
                    weight: FontWeight.w700,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              [
                l10n.analyticsRepeatRow(
                  formatNumber(rows[i].count),
                  _wat(rows[i].lastAt, locale),
                ),
                if ((rows[i].lastRcDescription ?? '').isNotEmpty)
                  '${rows[i].lastRc ?? ''} ${rows[i].lastRcDescription}'.trim(),
              ].join(' · '),
              style: AppText.body(size: 12, color: AppColors.textTertiary),
            ),
          ],
        ],
      ),
    );
  }
}
