import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokopay/core/api/models/auth_models.dart';
import 'package:pokopay/features/auth/presentation/auth_controller.dart';
import 'package:pokopay/features/merchant/data/merchant_repository.dart';
import 'package:pokopay/features/merchant/presentation/merchant_providers.dart';
import 'package:pokopay/features/reports/sales_overview.dart';
import 'package:pokopay/shared/widgets/date_range_chip.dart';

import '../helpers/fakes.dart';

class OwnerAuth extends AuthController {
  @override
  AuthState build() => const AuthState(
    status: AuthStatus.authenticated,
    user: UserInfoResponse(mid: 'M1', role: 'OWNER'),
  );
}

void main() {
  final now = DateTime(2026, 11, 18, 14, 30);

  test('a picked range round-trips as a period code', () {
    final p = customSalesPeriod(DateTime(2026, 11, 10), DateTime(2026, 11, 1));
    expect(p, 'CUSTOM:2026-11-01:2026-11-10'); // reversed ends are sorted
    final c = parseCustomPeriod(p)!;
    expect(c.start, DateTime(2026, 11, 1));
    expect(c.end, DateTime(2026, 11, 10));
    expect(salesPeriodDays(p), 10);
    expect(parseCustomPeriod('WEEKLY'), isNull);
    expect(parseCustomPeriod('CUSTOM:nope:2026-11-10'), isNull);
    expect(parseCustomPeriod('CUSTOM:2026-11-10:2026-11-01'), isNull);
  });

  test('a past range ends at its last day; the comparison sits before it', () {
    final w = SalesWindow.of('CUSTOM:2026-11-01:2026-11-10', now);
    expect(w.start, DateTime(2026, 11, 1));
    expect(w.end, DateTime(2026, 11, 10, 23, 59, 59));
    expect(w.previousStart, DateTime(2026, 10, 22));
    expect(w.previousEnd, DateTime(2026, 10, 31));
    expect(w.days, 10);
  });

  test('a range ending today runs to now', () {
    final w = SalesWindow.of('CUSTOM:2026-11-15:2026-11-18', now);
    expect(w.end, now);
  });

  test('chart bars follow the range length', () {
    expect(bucketUnit('CUSTOM:2026-11-18:2026-11-18'), BucketUnit.hour);
    expect(bucketCount('CUSTOM:2026-11-18:2026-11-18'), 24);
    expect(bucketUnit('CUSTOM:2026-09-01:2026-11-18'), BucketUnit.day);
    expect(bucketCount('CUSTOM:2026-09-01:2026-11-18'), 79);
    expect(bucketUnit('CUSTOM:2026-01-01:2026-11-18'), BucketUnit.month);
    expect(bucketCount('CUSTOM:2026-01-01:2026-11-18'), 12);
    final idx = bucketIndex(
      DateTime(2026, 11, 3, 9),
      DateTime(2026, 11, 1),
      'CUSTOM:2026-11-01:2026-11-10',
    );
    expect(idx, 2);
  });

  test('DateWindow counts both ends', () {
    expect(const DateWindow.days(7).dayCount, 7);
    expect(
      DateWindow.custom(
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 10, 23, 59, 59),
      ).dayCount,
      10,
    );
  });

  ProviderContainer containerFor(FakeAdapter adapter) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authControllerProvider.overrideWith(OwnerAuth.new),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('Sales and Analytics ask for exactly the picked days', () async {
    final adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/reports/sales')) return json({'totalSales': 1});
      return json([]);
    });
    final c = containerFor(adapter);
    c
        .read(salesPeriodProvider.notifier)
        .set(customSalesPeriod(DateTime(2026, 11, 1), DateTime(2026, 11, 10)));
    await c.read(salesReportProvider.future);
    await c.read(cardAnalyticsProvider.future);
    final sales = adapter.requests.firstWhere(
      (r) => r.path.endsWith('/reports/sales'),
    );
    expect(sales.queryParameters['period'], 'CUSTOM');
    expect(sales.queryParameters['startDate'], '2026-11-01');
    expect(sales.queryParameters['endDate'], '2026-11-10');
    final scheme = adapter.requests.firstWhere(
      (r) => r.path.endsWith('/by-scheme'),
    );
    expect(scheme.queryParameters['startDate'], '2026-11-01');
    expect(scheme.queryParameters['endDate'], '2026-11-10');
  });

  test('Insights asks for the picked window', () async {
    final adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/summary-comparison')) {
        return json({'current': {}});
      }
      return json([]);
    });
    final c = containerFor(adapter);
    final w = DateWindow.custom(
      DateTime(2026, 10, 1),
      DateTime(2026, 10, 14, 23, 59, 59),
    );
    final s = await c.read(insightsProvider(w).future);
    expect(s.byDay, hasLength(14));
    final summary = adapter.requests.firstWhere(
      (r) => r.path.endsWith('/summary-comparison'),
    );
    expect(summary.queryParameters['startDate'], '2026-10-01');
    expect(summary.queryParameters['endDate'], '2026-10-14');
  });
}
