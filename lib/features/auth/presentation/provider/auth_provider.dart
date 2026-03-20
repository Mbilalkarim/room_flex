import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:room_flex/configs/networking/api_response.dart';
import 'package:room_flex/configs/resources/app_context.dart';
import 'package:room_flex/configs/utils/shared_prefs.dart';
import 'package:room_flex/configs/resources/const/shared_pref_keys.dart';

import 'package:room_flex/features/dashboard/presentation/view/main_navigation_shell.dart';
import 'package:room_flex/features/dashboard/presentation/view/tenant_dashboard.dart';
import '../../data/models/auth_models.dart';
import '../../domain/usecases/forgot_password_use_case.dart';
import '../../domain/usecases/reset_password_use_case.dart';
import '../../domain/usecases/sign_in_use_case.dart';
import '../../domain/usecases/sign_out_use_case.dart';
import '../../domain/usecases/get_profile_use_case.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider with ChangeNotifier {
  final SignInUseCase signInUseCase;
  final GetProfileUseCase getProfileUseCase;
  final ForgotPasswordUseCase forgotPasswordUseCase;
  final ResetPasswordUseCase resetPasswordUseCase;
  final SignOutUseCase signOutUseCase;

  AuthProvider({
    required this.signInUseCase,
    required this.getProfileUseCase,
    required this.forgotPasswordUseCase,
    required this.resetPasswordUseCase,
    required this.signOutUseCase,
  });

  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;

  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated;
  bool get isLoading => _state == AuthState.loading;

  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isOwner => _user?.isOwner ?? false;
  bool get isTenant => _user?.isTenant ?? false;
  bool get isStaff => _user?.isStaff ?? false;

  Permissions? get permissions => _user?.permissions;

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  // ─── Sign In ───────────────────────────────────────────────────────────────
  Future<ApiResponse> signIn({
    required String email,
    required String password,
    String? tenantName,
    String? deviceName,
  }) async {
    try {
      _setState(AuthState.loading);
      _errorMessage = null;

      // 1. Call real API
      final response = await signInUseCase(
        email: email.trim(),
        password: password,
        tenantName: tenantName,
        deviceName: deviceName,
      );

      if (response.status == Status.success) {
        final userData = response.data as User?;

        if (userData != null) {
          _user = userData;
          _setState(AuthState.authenticated);

          // Save token
          if (userData.token != null) {
            await SharedPrefs.setString(
              SharedPreferencesKey.accessToken,
              userData.token!,
            );
          }

          // Navigate based on role
          _navigateAfterLogin();
        } else {
          _errorMessage = "Invalid response data";
          _setState(AuthState.error);
        }
      } else {
        _errorMessage = response.message ?? "Invalid credentials";
        _setState(AuthState.error);
      }

      return response;
    } catch (e) {
      _errorMessage = e.toString();
      _setState(AuthState.error);
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Get Profile (Session Restore) ───────────────────────────────────────
  Future<ApiResponse> getProfile() async {
    try {
      _errorMessage = null;
      // Don't set state to loading to avoid splash weirdness
      final response = await getProfileUseCase();

      if (response.status == Status.success) {
        _user = response.data as User?;
        _setState(AuthState.authenticated);
      } else {
        // Token invalid or expired
        _setState(AuthState.unauthenticated);
        // Optional: clear token
        await signOut();
      }
      return response;
    } catch (e) {
      _state = AuthState.error;
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  void _navigateAfterLogin() {
    if (isAdmin || isOwner || isStaff) {
      // Go to the shell which has the bottom nav and permission-based screens
      appContext().go(MainNavigationShell.route);
    } else if (isTenant) {
      appContext().go(TenantDashboardScreen.route);
    }
  }

  // ─── Forgot Password ─────────────────────────────────────────────────────
  Future<ApiResponse> forgotPassword({required String email}) async {
    try {
      _setState(AuthState.loading);
      final response = await forgotPasswordUseCase(email: email.trim());
      response.status == Status.success
          ? _setState(AuthState.initial)
          : _setState(AuthState.error);
      _errorMessage = response.message;
      return response;
    } catch (e) {
      _setState(AuthState.error);
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Reset Password ──────────────────────────────────────────────────────
  Future<ApiResponse> resetPassword({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      _setState(AuthState.loading);

      final response = await resetPasswordUseCase(
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        // Note: Token handling depends on implementation
      );

      response.status == Status.success
          ? _setState(AuthState.initial)
          : _setState(AuthState.error);

      return response;
    } catch (e) {
      _setState(AuthState.error);
      return ApiResponse(status: Status.error, message: e.toString());
    }
  }

  // ─── Sign Out ────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    _setState(AuthState.loading);

    try {
      // Call remote API completely
      await signOutUseCase();
    } catch (_) {
      // Ignore if network call fails, we still want to log out locally
    }

    await SharedPrefs.remove(SharedPreferencesKey.accessToken);
    _user = null;
    _setState(AuthState.unauthenticated);

    // Attempt navigation safely
    try {
      appContext().go('/signin');
    } catch (e) {
      debugPrint("Nav error on sign out: $e");
    }
  }

  // Permission Helpers (All preserved)
  bool hasPermission(bool permission) => isAdmin || isOwner || permission;

  bool canAccessDashboard() =>
      isAdmin || isOwner || (permissions?.dashboardView ?? false);
  bool canAccessProperties() =>
      isAdmin || isOwner || (permissions?.hasAnyPropertyPermission ?? false);
  bool canAccessTenants() =>
      isAdmin || isOwner || (permissions?.hasAnyTenantPermission ?? false);
  bool canAccessPayments() =>
      isAdmin || isOwner || (permissions?.hasAnyPaymentPermission ?? false);
  bool canAccessComplaints() =>
      isAdmin || isOwner || (permissions?.hasAnyComplaintPermission ?? false);
  bool canAccessMaintenance() =>
      isAdmin || isOwner || (permissions?.hasAnyMaintenancePermission ?? false);
  bool canAccessUtilities() =>
      isAdmin || isOwner || (permissions?.hasAnyUtilityPermission ?? false);
  bool canAccessWarnings() =>
      isAdmin || isOwner || (permissions?.hasAnyWarningPermission ?? false);
  bool canAccessStaff() =>
      isAdmin || isOwner || (permissions?.hasAnyStaffPermission ?? false);
  bool canAccessReports() =>
      isAdmin || isOwner || (permissions?.reportsView ?? false);

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
