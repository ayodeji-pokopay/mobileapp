import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokopay/core/api/models/auth_models.dart';
import 'package:pokopay/core/api/models/insights_models.dart';
import 'package:pokopay/features/auth/presentation/auth_controller.dart';
import 'package:pokopay/features/merchant/data/merchant_repository.dart';
import 'package:pokopay/features/merchant/presentation/merchant_providers.dart';
import 'package:pokopay/features/reports/card_analytics.dart';

import '../helpers/fakes.dart';

class OwnerAuth extends AuthController {
  @override
  AuthState build() => const AuthState(
    status: AuthStatus.authenticated,
    user: UserInfoResponse(mid: 'M1', role: 'OWNER'),
  );
}

Map<String, dynamic> bucket(String label, int count, int approved) => {
  'label': label,
  'count': count,
  'approved': approved,
  'approvalRate': count == 0 ? 0 : approved / count * 100,
  'approvedAmount': '8423000.00',
  'avgDurationMs': null,
};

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

void main() {
  test('fetches every breakdown for the Sales window, in naira', () async {
    final adapter = FakeAdapter((o) async {
      final name = o.path.split('/').last;
      return switch (name) {
        'decline-reason-groups' => json([
          {'group': 'issuer', 'count': 4, 'examples': []},
        ]),
        'by-entry-mode' => json([
          bucket('CONTACT_CHIP', 8, 7),
          bucket('FALLBACK', 2, 1),
        ]),
        _ => json([bucket('VISA', 10, 8)]),
      };
    });
    final c = containerFor(adapter);
    final a = await c.read(cardAnalyticsProvider.future);
    expect(a.schemes!.single.approvedAmount, 8423000); // not divided by 100
    expect(a.declines!.single.group, 'ISSUER');
    expect(a.fallbackCount, 2);
    expect(a.totals!.rate, 80);
    final bank = adapter.requests.firstWhere(
      (r) => r.path.endsWith('/by-bank'),
    );
    expect(bank.queryParameters['limit'], 10);
    expect(bank.queryParameters['startDate'], isNotNull);
    expect(bank.queryParameters['endDate'], isNotNull);
  });

  test('endpoints not deployed yet come back null, not an error', () async {
    final adapter = FakeAdapter((o) async {
      if (o.path.endsWith('/by-scheme') || o.path.endsWith('/by-bank')) {
        return json([bucket('VISA', 1, 1)]);
      }
      return json({'status': 404, 'code': 'NOT_FOUND'}, status: 404);
    });
    final a = await containerFor(adapter).read(cardAnalyticsProvider.future);
    expect(a.schemes, isNotNull);
    expect(a.entryModes, isNull);
    expect(a.onlineOffline, isNull);
    expect(a.declines, isNull);
    expect(a.isUnavailable, isFalse);
  });

  test('a server error still surfaces', () async {
    final adapter = FakeAdapter(
      (o) async => json({'status': 500}, status: 500),
    );
    await expectLater(
      containerFor(adapter).read(cardAnalyticsProvider.future),
      throwsA(anything),
    );
  });

  test('visible rows drop empty labels and put UNKNOWN last', () {
    ApprovalBucket b(String l, int n) => ApprovalBucket(
      label: l,
      count: n,
      approved: n,
      approvalRate: 100,
      approvedAmount: 0,
    );
    expect(
      visibleBuckets([
        b('UNKNOWN', 3),
        b('CONTACT_CHIP', 5),
        b('KEYED', 0),
        b('CONTACTLESS', 1),
      ]).map((e) => e.label),
      ['CONTACT_CHIP', 'CONTACTLESS', 'UNKNOWN'],
    );
    expect(
      visibleDeclines(const [
        DeclineGroup(group: 'OTHER', count: 1),
        DeclineGroup(group: 'LIMIT', count: 5),
        DeclineGroup(group: 'FRAUD', count: 0),
      ]).map((g) => g.group),
      ['LIMIT', 'OTHER'],
    );
    expect(formatRatePct(92.39), '92.39%');
    expect(const CardAnalytics().isUnavailable, isTrue);
  });
}
