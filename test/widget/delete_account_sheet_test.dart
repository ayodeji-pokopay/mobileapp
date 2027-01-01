import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pokopay/features/auth/presentation/auth_controller.dart';
import 'package:pokopay/features/settings/presentation/security_screen.dart';
import 'package:pokopay/l10n/generated/app_localizations.dart';

class _DeletingController extends AuthController {
  @override
  AuthState build() => const AuthState(status: AuthStatus.authenticated);

  @override
  Future<void> deleteAccount({required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    // The server has revoked the session, so a request still in flight gets a
    // 401 and signs the user out before this call finishes.
    state = const AuthState(status: AuthStatus.unauthenticated);
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('deleting the account lands on login, not an empty screen', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authControllerProvider.overrideWith(_DeletingController.new),
      ],
    );
    addTearDown(container.dispose);
    final authChanged = ValueNotifier(0);
    addTearDown(authChanged.dispose);
    container.listen(authControllerProvider, (_, _) => authChanged.value++);

    final router = GoRouter(
      initialLocation: '/settings',
      refreshListenable: authChanged,
      redirect: (_, state) {
        final signedOut =
            container.read(authControllerProvider).status ==
            AuthStatus.unauthenticated;
        return signedOut && state.matchedLocation != '/login' ? '/login' : null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (_, _) => const Scaffold(body: Text('LOGIN')),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/security'),
              child: const Text('SECURITY'),
            ),
          ),
        ),
        GoRoute(
          path: '/security',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => showDeleteAccountSheet(context),
              child: const Text('DELETE'),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('SECURITY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DELETE'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'a-password');
    await tester.tap(find.byKey(const Key('deleteAccountConfirm')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('LOGIN'), findsOneWidget);
    expect(find.byKey(const Key('deleteAccountConfirm')), findsNothing);
    expect(find.text('Your account has been deleted.'), findsOneWidget);
  });
}
