import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokopay/core/api/models/auth_models.dart';
import 'package:pokopay/features/auth/presentation/auth_controller.dart';
import 'package:pokopay/features/merchant/data/merchant_repository.dart';
import 'package:pokopay/features/merchant/presentation/merchant_providers.dart';

import '../helpers/fakes.dart';

class OwnerAuth extends AuthController {
  @override
  AuthState build() => const AuthState(
    status: AuthStatus.authenticated,
    user: UserInfoResponse(mid: 'M1', role: 'OWNER'),
  );
}

Map<String, dynamic> row(String tid, int day, int amount) => {
  'transactionRef': '$tid-$day',
  'tid': tid,
  'amount': amount,
  'status': 'APPROVED',
  'completedAt': '2026-11-${day.toString().padLeft(2, '0')}T12:00:00Z',
};

void main() {
  test('several terminals page separately and merge newest first', () async {
    // A sells daily (two pages); B once, long ago.
    final pages = {
      'A': [
        [row('A', 8, 1), row('A', 7, 1)],
        [row('A', 6, 1), row('A', 2, 1)],
      ],
      'B': [
        [row('B', 3, 9)],
      ],
    };
    final adapter = FakeAdapter((o) async {
      final q = o.queryParameters;
      if (o.path.endsWith('/reports/sales')) {
        final tid = q['tid'] as String;
        expect(q['compare'], true);
        return json({
          'totalSales': tid == 'A' ? 4 : 9,
          'totalTransactionCount': tid == 'A' ? 4 : 1,
          'terminalBreakdown': [
            {'tid': tid, 'totalSales': tid == 'A' ? 4 : 9},
          ],
        });
      }
      final tid = q['tid'] as String;
      final page = q['page'] as int;
      final list = pages[tid]!;
      return json({
        'content': page < list.length ? list[page] : [],
        'totalElements': list.expand((p) => p).length,
        'last': page >= list.length - 1,
      });
    });
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(OwnerAuth.new),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(salesTerminalFilterProvider.notifier).set({'B', 'A'});

    final report = await container.read(salesReportProvider.future);
    expect(report.totalSales, 13);
    expect(report.terminalBreakdown.map((t) => t.tid).toSet(), {'A', 'B'});

    final filter = (
      status: null,
      last4: null,
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 8),
      tids: 'A,B',
      schemes: null,
    );
    final paged = await container.read(transactionsListProvider(filter).future);
    // Everything loaded, in date order, with B's sale between A's.
    expect(paged.items.map((t) => t.reference), [
      'A-8',
      'A-7',
      'A-6',
      'B-3',
      'A-2',
    ]);
    expect(paged.total, 5);
    expect(paged.hasMore, isFalse);
  });

  test('with salesFilters the backend gets every terminal and scheme in '
      'one CUSTOM-range call', () async {
    final adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/reports/sales')) {
        return json({'totalSales': 7, 'totalTransactionCount': 1});
      }
      return json({'content': [], 'last': true, 'totalElements': 0});
    });
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(OwnerAuth.new),
        salesFiltersSupportedProvider.overrideWithValue(true),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(salesPeriodProvider.notifier).set('YEARLY');
    container.read(salesTerminalFilterProvider.notifier).set({'B', 'A'});
    container.read(salesCardSchemeFilterProvider.notifier).set({'VISA'});

    await container.read(salesReportProvider.future);
    final sales = adapter.requests
        .where((r) => r.path.endsWith('/reports/sales'))
        .toList();
    expect(sales, hasLength(1));
    final q = sales.single.queryParameters;
    expect(q['tid'], ['A', 'B']);
    expect(q['cardScheme'], ['VISA']);
    // No YEARLY on the backend: an exact 365-day range instead.
    expect(q['period'], 'CUSTOM');
    final start = DateTime.parse(q['startDate'] as String);
    final end = DateTime.parse(q['endDate'] as String);
    expect(end.difference(start).inDays, 364);

    await container.read(salesWindowTxnsProvider.future);
    final txnCalls = adapter.requests
        .where((r) => r.path.endsWith('/merchant/transactions'))
        .toList();
    expect(txnCalls, hasLength(2)); // current + previous window
    expect(txnCalls.first.queryParameters['tid'], ['A', 'B']);
    expect(txnCalls.first.queryParameters['cardScheme'], ['VISA']);
  });

  test('one terminal gets a breakdown row from its own totals', () async {
    final adapter = FakeAdapter(
      (o) async => json({
        'totalSales': 42,
        'totalTransactionCount': 3,
        'terminalBreakdown': [],
      }),
    );
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(OwnerAuth.new),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(salesTerminalFilterProvider.notifier).set({'A'});
    final r = await container.read(salesReportProvider.future);
    expect(r.terminalBreakdown.single.tid, 'A');
    expect(r.terminalBreakdown.single.totalSales, 42);
    expect(r.terminalBreakdown.single.transactionCount, 3);
  });

  test('a 403 for a terminal that moved away drops it and retries', () async {
    final adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/merchant/terminals')) {
        return json([
          {'tid': 'A'},
        ]);
      }
      final tids = o.queryParameters['tid'];
      final asked = tids is List ? tids : [tids];
      if (asked.contains('GONE')) {
        return json({
          'status': 403,
          'code': 'FORBIDDEN',
          'message': 'Terminal GONE does not belong to this merchant',
        }, status: 403);
      }
      if (o.path.endsWith('/reports/sales')) {
        return json({'totalSales': 5, 'totalTransactionCount': 1});
      }
      return json({'content': [], 'last': true, 'totalElements': 0});
    });
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(OwnerAuth.new),
        salesFiltersSupportedProvider.overrideWithValue(true),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sub = container.listen(salesReportProvider, (_, _) {});
    addTearDown(sub.close);
    container.read(salesTerminalFilterProvider.notifier).set({'A', 'GONE'});

    // The pending read resolves with the retried report, not an error.
    final r = await container.read(salesReportProvider.future);
    expect(container.read(salesTerminalFilterProvider), {'A'});
    expect(r.totalSales, 5);
  });

  test('a 403 with nothing stale is passed through', () async {
    final adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/merchant/terminals')) {
        return json([
          {'tid': 'A'},
        ]);
      }
      return json({'status': 403, 'code': 'FORBIDDEN'}, status: 403);
    });
    final container = ProviderContainer(
      // Like the app: client errors are not retried.
      retry: (_, _) => null,
      overrides: [
        authControllerProvider.overrideWith(OwnerAuth.new),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(salesTerminalFilterProvider.notifier).set({'A'});
    await expectLater(
      container.read(salesReportProvider.future),
      throwsA(anything),
    );
    expect(container.read(salesTerminalFilterProvider), {'A'});
  });
}
