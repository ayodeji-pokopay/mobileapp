import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokopay/core/api/models/auth_models.dart';
import 'package:pokopay/core/api/models/transaction_models.dart';
import 'package:pokopay/features/auth/presentation/auth_controller.dart';
import 'package:pokopay/features/merchant/data/merchant_repository.dart';
import 'package:pokopay/features/merchant/presentation/merchant_providers.dart';
import 'package:pokopay/l10n/generated/app_localizations.dart';
import 'package:pokopay/shared/card_present.dart';

import '../helpers/fakes.dart';

class RoleAuth extends AuthController {
  RoleAuth(this.role);
  final String role;
  @override
  AuthState build() => AuthState(
    status: AuthStatus.authenticated,
    user: UserInfoResponse(mid: 'M1', role: role),
  );
}

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('transactions parse the card-present fields leniently', () {
    final t = TransactionResponse.fromJson({
      'onlinePin': 'true',
      'entryMode': 'CONTACTLESS',
      'cvmMethod': 'ONLINE_PIN',
      'fallback': false,
    });
    expect(t.onlinePin, isTrue);
    expect(t.fallback, isFalse);
    expect(entryModeLabel(t, l10n), 'Tap (contactless)');
    expect(verificationLabel(t, l10n), 'Online PIN');
  });

  test('fallback wins, the PIN flag fills in, older sales show nothing', () {
    expect(
      entryModeLabel(
        const TransactionResponse(entryMode: 'MAGSTRIPE', fallback: true),
        l10n,
      ),
      'Swipe after chip failed',
    );
    expect(
      verificationLabel(
        const TransactionResponse(cvmMethod: 'UNKNOWN', onlinePin: false),
        l10n,
      ),
      'Offline PIN',
    );
    const old = TransactionResponse();
    expect(entryModeLabel(old, l10n), isNull);
    expect(verificationLabel(old, l10n), isNull);
    expect(
      entryModeLabel(const TransactionResponse(entryMode: 'UNKNOWN'), l10n),
      isNull,
    );
  });

  ProviderContainer containerFor(String role, FakeAdapter adapter) {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authControllerProvider.overrideWith(() => RoleAuth(role)),
        merchantRepositoryProvider.overrideWithValue(
          MerchantRepository(fakeApi((_) async => json({}), adapter: adapter)),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('merchants never call the platform endpoints', () async {
    final adapter = FakeAdapter((o) async => json([]));
    final p = await containerFor(
      'OWNER',
      adapter,
    ).read(platformAnalyticsProvider.future);
    expect(p, isNull);
    expect(adapter.requests, isEmpty);
  });

  test('admins get platform-wide figures without a mid', () async {
    final adapter = FakeAdapter((o) async {
      final name = o.path.split('/').last;
      return switch (name) {
        'fallback-rate' => json({'total': 5210, 'fallback': 41, 'rate': 0.79}),
        'reversal-rate' => json({
          'approved': 4630,
          'reversed': 12,
          'rate': 0.26,
        }),
        'latency-percentiles' => json({
          'count': 0,
          'p50Ms': null,
          'p90Ms': null,
          'p95Ms': null,
          'p99Ms': null,
          'maxMs': null,
        }),
        'repeat-declines' => json([
          {
            'panMasked': '539983******1234',
            'count': 6,
            'lastAt': '2026-11-18T09:40:55Z',
            'lastRc': '55',
            'lastRcDescription': 'Incorrect PIN',
          },
        ]),
        'decline-reason-groups' => json([
          {
            'group': 'ISSUER',
            'count': 420,
            'examples': ['91', '05'],
          },
        ]),
        _ => json([]),
      };
    });
    final p = (await containerFor(
      'ADMIN',
      adapter,
    ).read(platformAnalyticsProvider.future))!;
    expect(p.fallback!.part, 41);
    expect(p.reversal!.total, 4630);
    expect(p.latency!.p50Ms, isNull);
    expect(p.declines!.single.examples, ['91', '05']);
    expect(
      p.repeatDeclines!.single.lastAt,
      DateTime.utc(2026, 11, 18, 9, 40, 55),
    );
    expect(
      adapter.requests.every(
        (r) =>
            r.path.startsWith('/api/v1/admin/reports/transactions/') &&
            !r.queryParameters.containsKey('mid'),
      ),
      isTrue,
    );
    final repeat = adapter.requests.firstWhere(
      (r) => r.path.endsWith('/repeat-declines'),
    );
    expect(repeat.queryParameters['minCount'], 3);
  });

  test('a refused platform report (403) is hidden, not an error', () async {
    final adapter = FakeAdapter(
      (o) async => json({'status': 403, 'code': 'FORBIDDEN'}, status: 403),
    );
    final p = await containerFor(
      'SUPER_ADMIN',
      adapter,
    ).read(platformAnalyticsProvider.future);
    expect(p!.isUnavailable, isTrue);
  });

  test('CSA is not treated as a platform admin', () async {
    final adapter = FakeAdapter((o) async => json([]));
    expect(
      await containerFor('CSA', adapter).read(platformAnalyticsProvider.future),
      isNull,
    );
  });
}
