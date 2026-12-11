import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pokopay/core/api/models/auth_models.dart';
import 'package:pokopay/core/api/models/business_models.dart';
import 'package:pokopay/core/api/models/merchant_models.dart';
import 'package:pokopay/core/api/models/transaction_models.dart';
import 'package:pokopay/core/config/app_config_provider.dart';
import 'package:pokopay/core/theme/app_theme.dart';
import 'package:pokopay/features/auth/presentation/auth_controller.dart';
import 'package:pokopay/features/merchant/presentation/merchant_providers.dart';
import 'package:pokopay/features/reports/presentation/reports_screen.dart';
import 'package:pokopay/core/api/models/insights_models.dart';
import 'package:pokopay/features/reports/card_analytics.dart';
import 'package:pokopay/features/reports/sales_overview.dart';
import 'package:pokopay/l10n/generated/app_localizations.dart';

class AdminAuth extends AuthController {
  @override
  AuthState build() => const AuthState(
    status: AuthStatus.authenticated,
    user: UserInfoResponse(mid: 'M1', role: 'ADMIN', merchantName: 'Shop'),
  );
}

class OwnerAuth extends AuthController {
  @override
  AuthState build() => const AuthState(
    status: AuthStatus.authenticated,
    user: UserInfoResponse(mid: 'M1', role: 'OWNER', merchantName: 'Shop'),
  );
}

TransactionResponse txn(DateTime at, num amount, String tid) =>
    TransactionResponse(
      transactionRef: 'R-${at.millisecondsSinceEpoch}-$tid',
      tid: tid,
      amount: amount,
      status: 'APPROVED',
      cardScheme: 'VISA',
      panMasked: '411111******1234',
      completedAt: at.toIso8601String(),
    );

Widget harness({
  CardAnalytics? analytics,
  PlatformAnalytics? platform,
  bool admin = false,
}) {
  final now = DateTime.now();
  final window = SalesWindow.of('WEEKLY', now);
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(
        admin ? AdminAuth.new : OwnerAuth.new,
      ),
      appConfigProvider.overrideWith((ref) => Future.error('offline')),
      terminalsProvider.overrideWith(
        (ref) async => const [
          TerminalResponse(tid: 'T1', label: 'Front counter'),
          TerminalResponse(tid: 'T2'),
        ],
      ),
      salesReportProvider.overrideWith(
        (ref) async => const MerchantSalesReportResponse(
          totalSales: 15000,
          totalTransactionCount: 3,
          totalFees: 150,
          netAmount: 14850,
          previousPeriod: PeriodTotals(totalSales: 10000),
          terminalBreakdown: [
            TerminalSummary(tid: 'T1', totalSales: 12000, transactionCount: 2),
          ],
          cardSchemeBreakdown: [
            CardSchemeSummary(cardScheme: 'VISA', totalSales: 15000),
          ],
        ),
      ),
      platformAnalyticsProvider.overrideWith((ref) async => platform),
      cardAnalyticsProvider.overrideWith(
        (ref) async => analytics ?? const CardAnalytics(),
      ),
      salesWindowTxnsProvider.overrideWith(
        (ref) async => (
          window: window,
          current: [
            txn(now.subtract(const Duration(hours: 1)), 12000, 'T1'),
            txn(now.subtract(const Duration(days: 2)), 3000, 'T2'),
          ],
          previous: [txn(window.previousStart, 10000, 'T1')],
          complete: true,
        ),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: const ReportsScreen(),
    ),
  );
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('overview renders every card on a phone-sized screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();

    expect(find.text('LAST TRANSACTIONS'), findsOneWidget);
    expect(find.text('Terminal'), findsOneWidget);

    final list = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final title in [
      'TRANSACTION FEES',
      'Export for accountant',
      'SALES PER TERMINAL',
      'Front counter',
      'BUSY TIMES',
      'Customise page',
    ]) {
      await tester.scrollUntilVisible(find.text(title), 300, scrollable: list);
      expect(find.text(title), findsWidgets);
    }

    // Busy times toggles between hours and weekdays.
    await tester.ensureVisible(find.text('BUSY TIMES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hourly'));
    await tester.pumpAndSettle();
    expect(
      find.text('Average sales per hour · vs previous period'),
      findsOneWidget,
    );

    // Customise sheet opens with the card list.
    await tester.tap(find.text('Customise page'));
    await tester.pumpAndSettle();
    expect(find.text('Restore default'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('terminal filter sheet selects and confirms', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminal'));
    await tester.pumpAndSettle();
    expect(find.text('Filter by terminal'), findsOneWidget);
    await tester.tap(find.text('Front counter').last);
    await tester.pump();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    // Badge shows one selected terminal.
    expect(find.text('1'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('analytics tab shows approval, declines and a fallback hint', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    ApprovalBucket b(String label, int count, int approved, double amount) =>
        ApprovalBucket(
          label: label,
          count: count,
          approved: approved,
          approvalRate: count == 0 ? 0 : approved / count * 100,
          approvedAmount: amount,
        );
    await tester.pumpWidget(
      harness(
        analytics: CardAnalytics(
          schemes: [
            b('VISA', 3, 2, 1500.52),
            b('MASTERCARD', 1, 1, 200),
            b('AMEX', 0, 0, 0),
          ],
          banks: [b('Access Bank', 4, 3, 1700.52)],
          entryModes: [
            b('CONTACT_CHIP', 2, 2, 1200),
            b('FALLBACK', 1, 0, 0),
            b('UNKNOWN', 1, 1, 500.52),
            b('KEYED', 0, 0, 0),
          ],
          onlineOffline: [b('ONLINE_PIN', 4, 3, 1700.52)],
          declines: const [
            DeclineGroup(group: 'LIMIT', count: 1),
            DeclineGroup(group: 'FRAUD', count: 0),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();

    expect(find.text('75.00%'), findsWidgets); // 3 of 4 overall
    expect(find.text('3 of 4 approved · ₦1,700.52'), findsWidgets);
    expect(find.text('Amex'), findsNothing); // no attempts, hidden
    final list = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final t in [
      'Not enough funds or over limit',
      'Swipe after chip failed',
      'Not recorded (older sales)',
      'Online PIN (checked by the bank)',
    ]) {
      await tester.scrollUntilVisible(find.text(t), 300, scrollable: list);
    }
    expect(
      find.textContaining('1 chip cards had to be swiped'),
      findsOneWidget,
    );
    expect(find.text('Flagged as possible fraud'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('analytics tab explains when the backend lacks it', (
    tester,
  ) async {
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.textContaining("aren't available yet"), findsOneWidget);
  });

  testWidgets('admins also see the platform section', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      harness(
        admin: true,
        analytics: const CardAnalytics(),
        platform: PlatformAnalytics(
          fallback: const RateStat(part: 41, total: 5210, rate: 0.79),
          reversal: const RateStat(part: 12, total: 4630, rate: 0.26),
          latency: const LatencyStats(
            count: 5180,
            p50Ms: 1210,
            p90Ms: 3400,
            p95Ms: 4820,
            p99Ms: 9210,
            maxMs: 28400,
          ),
          declines: const [
            DeclineGroup(group: 'ISSUER', count: 420, examples: ['91', '05']),
          ],
          repeatDeclines: [
            RepeatDecline(
              panMasked: '539983******1234',
              count: 6,
              lastAt: DateTime.utc(2026, 11, 18, 9, 40),
              lastRc: '55',
              lastRcDescription: 'Incorrect PIN',
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    final list = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final t in [
      'Platform · all merchants',
      '0.79%',
      '1.21 s',
      'Codes: 91, 05',
      '539983******1234',
    ]) {
      await tester.scrollUntilVisible(find.text(t), 300, scrollable: list);
    }
    // 09:40 UTC is 10:40 in Lagos.
    expect(find.textContaining('18 Nov, 10:40'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the period menu offers a custom range', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last week'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Last year'), findsOneWidget);
    await tester.tap(find.text('Custom range…'));
    await tester.pumpAndSettle();
    // The calendar opens. (Flutter's picker header overflows with the
    // test font's block glyphs; that's not our layout.)
    tester.takeException();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
  });
}
