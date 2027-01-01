import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/models/auth_models.dart';
import '../../../core/auth/session_events.dart';
import '../../../core/push/push_service.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/auth_repository.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

/// Permission names from `GET /auth/me`.
abstract final class Permissions {
  static const viewSales = 'VIEW_SALES';
  static const viewSettlements = 'VIEW_SETTLEMENTS';
  static const managePreferences = 'MANAGE_PREFERENCES';
  static const manageStaff = 'MANAGE_STAFF';
  static const shareReceipts = 'SHARE_RECEIPTS';
  static const exportReports = 'EXPORT_REPORTS';
  static const manageTerminals = 'MANAGE_TERMINALS';
  static const viewBankDetails = 'VIEW_BANK_DETAILS';
}

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.selectedTenantId,
    this.discoveredMid,
    this.error,
    this.errorCode,
    this.sessionExpired = false,
    this.idleSignedOut = false,
  });

  final AuthStatus status;
  final UserInfoResponse? user;
  final String? selectedTenantId;
  final String? discoveredMid;
  final String? error;
  final String? errorCode;

  /// True when the app signed the user out because the session could not
  /// be refreshed; the login screen shows a hint.
  final bool sessionExpired;

  /// Signed out by the inactivity timeout (Settings › Security).
  final bool idleSignedOut;

  String? get mid {
    final fromUser = user?.mid;
    if (fromUser != null && fromUser.isNotEmpty) return fromUser;
    return (discoveredMid ?? '').isEmpty ? null : discoveredMid;
  }

  /// True for platform users (admin, CSA) who are not tied to one merchant.
  bool get canSwitchMerchant =>
      status == AuthStatus.authenticated && (user?.mid ?? '').isEmpty;

  /// Permissions are additive; a user with none listed (owner, legacy
  /// backend) is treated as having all of them.
  bool hasPermission(String permission) {
    final perms = _perms;
    if (perms.isEmpty || _fullAccess) return true;
    return perms.contains(permission.trim().toUpperCase());
  }

  /// Backend casing and stray whitespace must never lock a cashier out.
  Set<String> get _perms => {
    for (final p in user?.permissions ?? const <String>[])
      if (p.trim().isNotEmpty) p.trim().toUpperCase(),
  };

  /// Owners and platform staff acting on a merchant have every permission,
  /// whatever subset the backend happens to list for them.
  bool get _fullAccess {
    final role = (user?.role ?? '').toUpperCase();
    const all = {'OWNER', 'SUPER_ADMIN', 'ADMIN', 'CSA'};
    return all.contains(role) || _perms.contains('MANAGE_MERCHANTS');
  }

  /// Pokopay admins (not CSA) who may read platform-wide reports.
  bool get isPlatformAdmin => const {
    'ADMIN',
    'SUPER_ADMIN',
  }.contains((user?.role ?? '').trim().toUpperCase());

  /// Staff who may not see balances or payouts (cashier view).
  bool get canViewMoney => hasPermission(Permissions.viewSettlements);
  bool get canViewSales => hasPermission(Permissions.viewSales);
  bool get canManagePreferences => hasPermission(Permissions.managePreferences);
  bool get isStaffView => !canViewMoney;
  bool get canShareReceipts => hasPermission(Permissions.shareReceipts);
  bool get canExportReports => hasPermission(Permissions.exportReports);
  bool get canManageTerminals => hasPermission(Permissions.manageTerminals);
  bool get canManageStaff => hasPermission(Permissions.manageStaff);

  /// Card machines a cashier is scoped to; empty means all.
  List<String> get terminalScope => [
    for (final t in user?.terminalIds ?? const <String>[])
      if (t.trim().isNotEmpty) t.trim().toUpperCase(),
  ];
  bool inScope(String? tid) {
    final scope = terminalScope;
    if (scope.isEmpty) return true;
    return tid != null && scope.contains(tid.trim().toUpperCase());
  }

  AuthState copyWith({
    AuthStatus? status,
    UserInfoResponse? user,
    String? selectedTenantId,
    String? discoveredMid,
    String? error,
    String? errorCode,
    bool? sessionExpired,
    bool? idleSignedOut,
  }) => AuthState(
    status: status ?? this.status,
    user: user ?? this.user,
    selectedTenantId: selectedTenantId ?? this.selectedTenantId,
    discoveredMid: discoveredMid ?? this.discoveredMid,
    error: error,
    errorCode: errorCode,
    sessionExpired: sessionExpired ?? this.sessionExpired,
    idleSignedOut: idleSignedOut ?? this.idleSignedOut,
  );
}

class AuthController extends Notifier<AuthState> {
  late final AuthRepository _repo;
  late final SecureStorage _storage;

  @override
  AuthState build() {
    _repo = ref.read(authRepositoryProvider);
    _storage = ref.read(secureStorageProvider);
    ref.listen(sessionEventsProvider, (_, _) => _onSessionExpired());
    Future.microtask(_bootstrap);
    return const AuthState(status: AuthStatus.unknown);
  }

  /// Deleting the account revokes the session, so requests refused while it
  /// runs are expected and must not show "session expired".
  bool _deletingAccount = false;
  bool _expiredWhileDeleting = false;

  void _onSessionExpired() {
    if (state.status != AuthStatus.authenticated) return;
    if (_deletingAccount) {
      _expiredWhileDeleting = true;
      return;
    }
    state = const AuthState(
      status: AuthStatus.unauthenticated,
      sessionExpired: true,
    );
  }

  Future<void> _bootstrap() async {
    try {
      final token = await _storage.readAccessToken().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      final refresh = await _storage.readRefreshToken().timeout(
        const Duration(seconds: 3),
        onTimeout: () => null,
      );
      if ((token == null || token.isEmpty) &&
          (refresh == null || refresh.isEmpty)) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      final user = await _repo.me().timeout(
        const Duration(seconds: 8),
        onTimeout: () => null,
      );
      if (user == null) {
        state = const AuthState(status: AuthStatus.unauthenticated);
        return;
      }
      state = AuthState(status: AuthStatus.authenticated, user: user);
      await _maybeDiscoverMid(user);
    } catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.toString(),
      );
    }
  }

  static const _selectedMidKey = 'selected_mid';

  /// Debug-only: pin platform users to a merchant for previews and
  /// screenshots, e.g. `--dart-define=DEV_MID=2POK00000000003`.
  static const _devMid = String.fromEnvironment('DEV_MID');

  Future<void> _maybeDiscoverMid(UserInfoResponse user) async {
    if ((user.mid ?? '').isNotEmpty) return;
    if (kDebugMode && _devMid.isNotEmpty) {
      state = state.copyWith(discoveredMid: _devMid);
      return;
    }
    // A merchant picked from the drawer earlier wins over discovery.
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getString(_selectedMidKey);
    if (remembered != null && remembered.isNotEmpty) {
      state = state.copyWith(discoveredMid: remembered);
      return;
    }
    final email = user.email;
    if (email == null || email.isEmpty) return;
    final mid = await _repo.discoverMidForEmail(email);
    if (mid == null || mid.isEmpty) return;
    state = state.copyWith(discoveredMid: mid);
  }

  Future<bool> _finishLogin({bool enableBiometric = false}) async {
    final me = await _repo.me();
    if (me == null) {
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        error: 'Could not load profile',
      );
      return false;
    }
    state = AuthState(status: AuthStatus.authenticated, user: me);
    await _maybeDiscoverMid(me);
    if (enableBiometric) {
      try {
        await _repo.enrolDevice();
      } on AuthException {
        // Enrolment is optional; the password login already succeeded.
      }
    }
    return true;
  }

  Future<bool> login(
    String email,
    String password, {
    bool enableBiometric = false,
  }) async {
    state = state.copyWith(
      error: null,
      sessionExpired: false,
      idleSignedOut: false,
    );
    try {
      await _repo.login(email: email, password: password);
      return _finishLogin(enableBiometric: enableBiometric);
    } on MfaStepRequired catch (step) {
      // Password accepted; the account needs its second factor. The login
      // screen sends the user to the 2FA screen, which finishes sign-in.
      ref.read(pendingMfaProvider.notifier).set(step);
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        errorCode: AuthException.mfaRequired,
      );
      return false;
    } on AuthException catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.message,
        errorCode: e.code,
      );
      return false;
    }
  }

  /// Second step of sign-in with an authenticator [code] or a [recoveryCode].
  /// Throws [AuthException] (codes [AuthException.mfaInvalidCode] /
  /// [AuthException.mfaExpired]) so the 2FA screen can say what went wrong.
  Future<bool> completeMfa({String? code, String? recoveryCode}) async {
    final step = ref.read(pendingMfaProvider);
    if (step == null || step.setup) {
      throw AuthException('Sign in again', code: AuthException.mfaExpired);
    }
    await _repo.verifyMfa(
      mfaToken: step.token,
      code: code,
      recoveryCode: recoveryCode,
    );
    ref.read(pendingMfaProvider.notifier).set(null);
    return _finishLogin();
  }

  /// Forced enrolment: the secret to add to an authenticator app.
  Future<MfaSetupInfo> startMfaSetup() {
    final step = ref.read(pendingMfaProvider);
    if (step == null || !step.setup) {
      throw AuthException('Sign in again', code: AuthException.mfaExpired);
    }
    return _repo.startMfaSetup(step.token);
  }

  /// Forced enrolment: confirm the first code. Returns the recovery codes;
  /// the session is stored but the app stays on the 2FA screen until the
  /// user has saved them and calls [finishMfaSetup].
  Future<List<String>> confirmMfaSetup(String code) async {
    final step = ref.read(pendingMfaProvider);
    if (step == null || !step.setup) {
      throw AuthException('Sign in again', code: AuthException.mfaExpired);
    }
    return _repo.confirmMfaSetup(setupToken: step.token, code: code);
  }

  Future<bool> finishMfaSetup() async {
    ref.read(pendingMfaProvider.notifier).set(null);
    return _finishLogin();
  }

  /// Back to the login form (step expired or the user gave up).
  void cancelMfa() => ref.read(pendingMfaProvider.notifier).set(null);

  /// Signs in with the enrolled device token. The caller must have passed
  /// the OS biometric prompt first.
  Future<bool> loginWithDevice() async {
    state = state.copyWith(
      error: null,
      sessionExpired: false,
      idleSignedOut: false,
    );
    try {
      await _repo.deviceLogin();
      return _finishLogin();
    } on AuthException catch (e) {
      state = AuthState(
        status: AuthStatus.unauthenticated,
        error: e.message,
        errorCode: e.code,
      );
      return false;
    }
  }

  /// Turn biometric sign-in on (enrol this device) or off (revoke it).
  Future<void> setBiometricEnabled(bool enabled) async {
    if (enabled) {
      await _repo.enrolDevice();
    } else {
      await _repo.revokeDevice();
    }
    ref.invalidate(deviceEnrolledProvider);
  }

  /// Point every merchant screen at [mid]. Only meaningful for users
  /// without a merchant of their own (see [AuthState.canSwitchMerchant]).
  void selectMerchant(String mid) {
    if (mid.isEmpty || mid == state.mid) return;
    state = state.copyWith(discoveredMid: mid);
    SharedPreferences.getInstance().then(
      (p) => p.setString(_selectedMidKey, mid),
    );
  }

  /// Permanently closes the signed-in user's account, then signs out.
  Future<void> deleteAccount({required String password}) async {
    final mid = state.mid;
    _deletingAccount = true;
    _expiredWhileDeleting = false;
    try {
      await _repo.deleteAccount(password: password);
      if (mid != null) {
        try {
          await ref.read(pushServiceProvider).unregister(mid: mid);
        } catch (_) {
          // The account is already gone; push cleanup is best effort.
        }
      }
    } catch (_) {
      // Still signed in as far as the server is concerned, unless the session
      // really did run out while we were asking.
      _deletingAccount = false;
      if (_expiredWhileDeleting) _onSessionExpired();
      rethrow;
    } finally {
      _deletingAccount = false;
    }
    ref.invalidate(deviceEnrolledProvider);
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> logout({bool idle = false}) async {
    final mid = state.mid;
    if (mid != null) {
      await ref.read(pushServiceProvider).unregister(mid: mid);
    }
    await _repo.logout();
    state = AuthState(status: AuthStatus.unauthenticated, idleSignedOut: idle);
  }
}

/// The second-factor step a password login is waiting on, if any.
class PendingMfaNotifier extends Notifier<MfaStepRequired?> {
  @override
  MfaStepRequired? build() => null;

  void set(MfaStepRequired? step) => state = step;
}

final pendingMfaProvider =
    NotifierProvider<PendingMfaNotifier, MfaStepRequired?>(
      PendingMfaNotifier.new,
    );

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Whether this install holds a device token for biometric sign-in.
final deviceEnrolledProvider = FutureProvider<bool>((ref) {
  return ref.watch(secureStorageProvider).hasDeviceToken();
});
