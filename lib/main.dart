import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'core/config/screenshot_mode.dart';
import 'shared/widgets/max_width_frame.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/api/api_error.dart';
import 'core/config/app_config_provider.dart';
import 'core/config/app_gate.dart';
import 'core/connectivity/offline_status.dart';
import 'core/l10n/locale_controller.dart';
import 'core/lock/app_lock.dart';
import 'core/lock/lock_screen.dart';
import 'core/push/push_registrar.dart';
import 'core/push/push_service.dart';
import 'core/session/session_timeout.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_controller.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/merchant/presentation/merchant_providers.dart';
import 'firebase_options.dart';
import 'l10n/generated/app_localizations.dart';

/// Sentry DSN, injected at build time:
/// `flutter build apk --dart-define=SENTRY_DSN=https://...`.
/// When empty (local dev), crash reporting is skipped entirely.
const _sentryDsn = String.fromEnvironment('SENTRY_DSN');
const _environment = String.fromEnvironment(
  'APP_ENV',
  defaultValue: 'development',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  final firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  if (firebaseOptions != null) {
    try {
      await Firebase.initializeApp(options: firebaseOptions);
      firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase init skipped: $e');
    }
  }

  final app = ProviderScope(retry: _retryPolicy, child: const PokopayApp());
  if (_sentryDsn.isEmpty) {
    runApp(app);
    return;
  }
  await SentryFlutter.init((options) {
    options.dsn = _sentryDsn;
    options.environment = _environment;
    options.tracesSampleRate = 0.2;
    options.sendDefaultPii = false;
    options.attachScreenshot = false;
    options.beforeSend = (event, hint) {
      // Never ship request bodies or auth headers.
      event.request = null;
      return event;
    };
  }, appRunner: () => runApp(SentryWidget(child: app)));
}

class PokopayApp extends ConsumerWidget {
  const PokopayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Force auth controller to build immediately so _bootstrap runs
    // without waiting for the first router redirect.
    ref.watch(authControllerProvider);
    // Registers the lifecycle observer that drives the app lock.
    ref.watch(appLockProvider);
    ref.listen(appConfigProvider, (_, next) {
      final s = next.asData?.value.security;
      if (s != null) {
        AppLockController.defaultTimeoutMinutes = s.lockTimeoutMinutes;
        SessionTimeoutController.defaultMinutes = s.sessionTimeoutMinutes;
      }
    });
    ref.watch(sessionTimeoutProvider);
    ref.watch(pushRegistrarProvider);
    ref.watch(pushMessagesProvider);
    final router = ref.watch(routerProvider);
    // Tapping a push opens the notification feed.
    ref.listen(pushTapProvider, (_, next) {
      final data = next.asData?.value;
      if (data != null) router.push(pushRouteFor(data));
    });
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final dark = switch (mode) {
      ThemeMode.dark => true,
      ThemeMode.light => false,
      ThemeMode.system => platformDark,
    };
    // Palette getters are read at build time; re-key the app so every
    // widget rebuilds when the palette flips.
    final theme = AppTheme.build(dark: dark);
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: dark ? Brightness.dark : Brightness.light,
      ),
    );

    // Refetch merchant data as soon as connectivity returns.
    ref.listen(connectivityProvider, (prev, next) {
      final wasOffline = prev?.asData?.value == false;
      if (wasOffline && next.asData?.value == true) {
        ref.invalidate(summaryProvider);
        ref.invalidate(settlementsProvider);
        ref.invalidate(salesReportProvider);
        ref.invalidate(weeklySalesProvider);
        ref.invalidate(terminalsProvider);
        ref.invalidate(merchantProfileProvider);
        ref.invalidate(walletProvider);
        ref.invalidate(recentTransactionsProvider);
        ref.invalidate(notificationsProvider);
      }
    });

    return MaterialApp.router(
      key: ValueKey('${AppColors.isDark}-${locale?.languageCode}'),
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: theme,
      routerConfig: router,
      // Let a mouse or trackpad drag scroll too (simulator, desktop testing).
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final l10n = AppLocalizations.of(context);
        return MaxWidthFrame(
          child: AppGate(
            updateTitle: l10n.updateRequiredTitle,
            updateBody: l10n.updateRequiredBody,
            updateButton: l10n.updateRequiredButton,
            maintenanceTitle: l10n.maintenanceTitle,
            blockedTitle: l10n.deviceBlockedTitle,
            blockedBody: l10n.deviceBlockedBody,
            child: Consumer(
              builder: (context, ref, _) {
                final lock = ref.watch(appLockProvider);
                final signedIn =
                    ref.watch(authControllerProvider).status ==
                    AuthStatus.authenticated;
                final show =
                    signedIn &&
                    (lock.locked || lock.covered) &&
                    !kScreenshotMode;
                return Stack(
                  children: [
                    Listener(
                      behavior: HitTestBehavior.translucent,
                      onPointerDown: (_) =>
                          ref.read(sessionTimeoutProvider.notifier).touch(),
                      child: child ?? const SizedBox.shrink(),
                    ),
                    if (show)
                      Positioned.fill(
                        child: LockScreen(
                          covered: lock.covered && !lock.locked,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

/// Riverpod retries failed providers with back-off by default. That is
/// right for flaky networks but wrong for definitive answers: a 4xx
/// (forbidden for this role, not found, validation) would otherwise be
/// hammered a dozen times per screen.
Duration? _retryPolicy(int retryCount, Object error) {
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status != null && status >= 400 && status < 500) return null;
  }
  if (error is ApiError) {
    final status = error.status;
    if (status != null && status >= 400 && status < 500) return null;
  }
  if (retryCount >= 3) return null;
  return Duration(milliseconds: 500 * (1 << retryCount));
}
