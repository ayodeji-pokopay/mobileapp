import 'package:flutter_test/flutter_test.dart';
import 'package:pokopay/core/api/models/merchant_models.dart';
import 'package:pokopay/core/api/models/transaction_models.dart';
import 'package:pokopay/features/reports/sales_overview.dart';

TransactionResponse txn(
  DateTime at,
  num amount, {
  String status = 'APPROVED',
  String tid = 'T1',
}) => TransactionResponse(
  transactionRef: 'REF-${at.millisecondsSinceEpoch}-$tid',
  tid: tid,
  amount: amount,
  status: status,
  completedAt: at.toIso8601String(),
);

void main() {
  // Sunday 8 Nov 2026, 22:30 local.
  final now = DateTime(2026, 11, 8, 22, 30);

  group('tidsKey', () {
    test('sorts, dedupes and drops blanks; empty is null', () {
      expect(tidsKey(['B', 'A', '', 'A']), 'A,B');
      expect(tidsKey(const []), isNull);
      expect(tidsFromKey('A,B'), ['A', 'B']);
      expect(tidsFromKey(null), isEmpty);
    });
  });

  group('SalesWindow', () {
    test('week ends today and the previous week sits right before it', () {
      final w = SalesWindow.of('WEEKLY', now);
      expect(w.start, DateTime(2026, 11, 2));
      expect(w.previousStart, DateTime(2026, 10, 26));
      expect(w.previousEnd, DateTime(2026, 11, 1));
    });

    test('today compares with yesterday', () {
      final w = SalesWindow.of('DAILY', now);
      expect(w.start, DateTime(2026, 11, 8));
      expect(w.previousStart, DateTime(2026, 11, 7));
      expect(w.previousEnd, DateTime(2026, 11, 7));
    });
  });

  group('bucketTotals', () {
    test('days for a week, approved only, out-of-window ignored', () {
      final w = SalesWindow.of('WEEKLY', now);
      final b = bucketTotals(
        [
          txn(DateTime(2026, 11, 2, 9), 100),
          txn(DateTime(2026, 11, 8, 21), 50),
          txn(DateTime(2026, 11, 8, 21), 999, status: 'FAILED'),
          txn(DateTime(2026, 11, 1, 9), 777), // previous window
        ],
        w.start,
        'WEEKLY',
      );
      expect(b, [100, 0, 0, 0, 0, 0, 50]);
    });

    test('hours for a day', () {
      final w = SalesWindow.of('DAILY', now);
      final b = bucketTotals(
        [txn(DateTime(2026, 11, 8, 14, 5), 20)],
        w.start,
        'DAILY',
      );
      expect(b.length, 24);
      expect(b[14], 20);
    });

    test('12 buckets for a year with the newest day in the last one', () {
      final w = SalesWindow.of('YEARLY', now);
      final b = bucketTotals(
        [txn(w.start, 1), txn(DateTime(2026, 11, 8, 1), 2)],
        w.start,
        'YEARLY',
      );
      expect(b.length, 12);
      expect(b.first, 1);
      expect(b.last, 2);
    });

    test('per terminal', () {
      final w = SalesWindow.of('WEEKLY', now);
      final m = bucketTotalsByTid(
        [
          txn(DateTime(2026, 11, 3), 10, tid: 'A'),
          txn(DateTime(2026, 11, 3), 5, tid: 'B'),
        ],
        w.start,
        'WEEKLY',
      );
      expect(m['A']![1], 10);
      expect(m['B']![1], 5);
    });
  });

  test('latestTransactions returns newest first', () {
    final list = latestTransactions([
      txn(DateTime(2026, 11, 1), 1),
      txn(DateTime(2026, 11, 3), 3),
      txn(DateTime(2026, 11, 2), 2),
      txn(DateTime(2026, 10, 2), 0),
    ], 3);
    expect(list.map((t) => t.amount), [3, 2, 1]);
  });

  group('busy times', () {
    test('weekday average divides by how often the day occurs', () {
      final w = SalesWindow.of('MONTHLY', now); // 10 Oct – 8 Nov
      // Thursdays in the window: 15, 22, 29 Oct and 5 Nov = 4.
      final b = busyByWeekday(
        current: [
          txn(DateTime(2026, 10, 15, 10), 400),
          txn(DateTime(2026, 11, 5, 10), 400),
        ],
        previous: const [],
        window: w,
      );
      expect(b.peak, 3); // Thursday
      expect(b.current[3], 200);
      expect(b.previous.every((v) => v == 0), isTrue);
    });

    test('hourly peak and empty window', () {
      final w = SalesWindow.of('WEEKLY', now);
      final b = busyByHour(
        current: [txn(DateTime(2026, 11, 4, 13), 70)],
        previous: [txn(DateTime(2026, 10, 28, 9), 7)],
        window: w,
      );
      expect(b.peak, 13);
      expect(b.current[13], 10);
      expect(b.previous[9], 1);
      expect(
        busyByHour(current: const [], previous: const [], window: w).isEmpty,
        isTrue,
      );
    });
  });

  group('mergeSalesReports', () {
    test('adds totals and combines breakdown rows', () {
      final merged = mergeSalesReports([
        MerchantSalesReportResponse(
          businessName: 'Shop',
          totalSales: 100,
          totalTransactionCount: 2,
          totalFees: 1,
          netAmount: 99,
          totalSettled: 500,
          cardSchemeBreakdown: const [
            CardSchemeSummary(cardScheme: 'VISA', totalSales: 60),
          ],
          terminalBreakdown: const [TerminalSummary(tid: 'A', totalSales: 100)],
          refunds: const CountAmount(count: 1, amount: 5),
          previousPeriod: const PeriodTotals(totalSales: 40),
        ),
        MerchantSalesReportResponse(
          totalSales: 50,
          totalTransactionCount: 1,
          totalSettled: 500,
          cardSchemeBreakdown: const [
            CardSchemeSummary(cardScheme: 'visa', totalAmount: 50),
          ],
          terminalBreakdown: const [TerminalSummary(tid: 'B', totalSales: 50)],
          previousPeriod: const PeriodTotals(totalSales: 10),
        ),
      ]);
      expect(merged.businessName, 'Shop');
      expect(merged.totalSales, 150);
      expect(merged.totalTransactionCount, 3);
      expect(merged.netAmount, 99);
      // Merchant-wide, not per terminal: not doubled.
      expect(merged.totalSettled, 500);
      expect(merged.cardSchemeBreakdown.single.amount, 110);
      expect(merged.terminalBreakdown.map((t) => t.tid), ['A', 'B']);
      expect(merged.refunds?.count, 1);
      expect(merged.previousPeriod?.totalSales, 50);
    });

    test('drops the comparison if any terminal lacks one', () {
      final merged = mergeSalesReports([
        const MerchantSalesReportResponse(
          previousPeriod: PeriodTotals(totalSales: 1),
        ),
        const MerchantSalesReportResponse(),
      ]);
      expect(merged.previousPeriod, isNull);
    });
  });

  test('mergedVisible holds back items older than an unfinished stream', () {
    final buffer = [
      txn(DateTime(2026, 11, 8), 1, tid: 'A'),
      txn(DateTime(2026, 11, 6), 2, tid: 'B'),
      txn(DateTime(2026, 11, 1), 3, tid: 'A'),
    ];
    // B still has more pages and has only reached 6 Nov.
    final visible = mergedVisible(buffer, [
      DateTime(2026, 11, 6).toIso8601String(),
    ]);
    expect(visible.map((t) => t.amount), [1, 2]);
    expect(mergedVisible(buffer, const []).length, 3);
  });

  group('OverviewLayout', () {
    test('round-trips and keeps gross pinned', () {
      final l = OverviewLayout(
        order: [...OverviewCard.values.reversed],
        hidden: {OverviewCard.export, OverviewCard.gross},
      );
      final back = OverviewLayout.decode(l.encode());
      expect(back.order, OverviewCard.values.reversed.toList());
      expect(back.hidden, {OverviewCard.export});
      expect(back.visible, isNot(contains(OverviewCard.export)));
    });

    test('garbage and old saves fall back sensibly', () {
      expect(OverviewLayout.decode('nonsense').isDefault, isTrue);
      expect(OverviewLayout.decode(null).isDefault, isTrue);
      final old = OverviewLayout.decode(
        '{"order":["refunds","gross","unknownCard"],"hidden":["nope"]}',
      );
      expect(old.order.first, OverviewCard.refunds);
      expect(old.order.length, OverviewCard.values.length);
      expect(old.hidden, isEmpty);
    });
  });

  group('fee summary', () {
    TransactionResponse fee(
      String scheme,
      num amount,
      num fee, {
      String status = 'APPROVED',
      int day = 3,
    }) => TransactionResponse(
      transactionRef: 'F-$scheme-$amount-$day',
      tid: 'T1',
      cardScheme: scheme,
      amount: amount,
      feeAmount: fee,
      status: status,
      panMasked: '5399********1234',
      completedAt: DateTime(2026, 11, day, 9, 5).toIso8601String(),
    );

    test('groups approved sales by scheme with rate and total', () {
      final f = feeSummary([
        fee('VISA', 1000, 5),
        fee('visa', 1000, 5),
        fee('MASTERCARD', 4000, 20),
        fee('VISA', 9999, 99, status: 'FAILED'),
        fee('', 100, 1),
      ]);
      expect(f.rows.map((r) => r.scheme), ['MASTERCARD', 'VISA', 'OTHER']);
      final visa = f.rows[1];
      expect(visa.count, 2);
      expect(visa.gross, 2000);
      expect(visa.fees, 10);
      expect(visa.net, 1990);
      expect(visa.rate, closeTo(0.5, 1e-9));
      expect(f.total.gross, 6100);
      expect(f.total.fees, 31);
      expect(feeSummary(const []).total.rate, 0);
    });

    test('CSV lists approved rows oldest first, then the summary', () {
      final csv = feeSummaryCsv(
        txns: [
          fee('VISA', 1000, 5, day: 4),
          fee('MASTERCARD', 2000, 10, day: 2),
          fee('VISA', 50, 1, status: 'FAILED'),
        ],
        business: 'Mama "Put", Ikeja',
        currency: 'NGN',
        from: DateTime(2026, 11, 2),
        to: DateTime(2026, 11, 8),
        terminalName: (tid) => 'Front counter',
      );
      final lines = csv.split('\r\n');
      expect(lines[0], 'Business,"Mama ""Put"", Ikeja"');
      expect(lines[1], 'Period,2026-11-02 to 2026-11-08');
      expect(lines[4], startsWith('Date,Time,Reference,Terminal'));
      expect(
        lines[5],
        '2026-11-02,09:05,F-MASTERCARD-2000-2,Front counter,MASTERCARD,'
        '5399********1234,2000.00,10.00,1990.00',
      );
      expect(lines[6], startsWith('2026-11-04,09:05,F-VISA-1000-4'));
      expect(csv, isNot(contains('50.00')));
      expect(csv, contains('Total,2,3000.00,15.00,2985.00,0.50'));
    });
  });

  test('feeSummaryFromReport uses the report breakdown, UNKNOWN as other', () {
    final f = feeSummaryFromReport(
      const MerchantSalesReportResponse(
        cardSchemeBreakdown: [
          CardSchemeSummary(
            cardScheme: 'VISA',
            totalSales: 11000,
            transactionCount: 2,
            fees: 55,
          ),
          CardSchemeSummary(
            cardScheme: 'UNKNOWN',
            totalSales: 2000,
            transactionCount: 1,
            fees: 10,
          ),
          CardSchemeSummary(cardScheme: 'AMEX', transactionCount: 0),
        ],
      ),
    );
    expect(f.rows.map((r) => r.scheme), ['VISA', 'OTHER']);
    expect(f.total.gross, 13000);
    expect(f.total.fees, 65);
    expect(f.total.net, 12935);
    expect(f.total.count, 3);
  });
}
