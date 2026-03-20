// lib/core/providers/splash_provider.dart

import 'package:flutter/material.dart';
import '../../../../configs/resources/const/shared_pref_keys.dart';
import '../../../../configs/utils/shared_prefs.dart';

class SplashProvider with ChangeNotifier {
  bool _isLoading = true;
  bool _hasSeenOnboarding = false;
  bool _isAuthenticated = false;

  // Public getters
  bool get isLoading => _isLoading;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get isAuthenticated => _isAuthenticated;

  /// Call once from SplashScreen
  Future<void> initialize() async {
    if (!_isLoading) return; // Prevent double execution

    try {
      // Minimum splash time for beauty
      await Future.delayed(const Duration(milliseconds: 2600));

      // Ensure SharedPrefs is initialized

      // Read values safely using your wrapper
      final hasSeen =
          SharedPrefs.getBool(
            SharedPreferencesKey.hasCompletedOnboarding,
            defaultValue: false,
          ) ??
          false;

      final token = SharedPrefs.getString(SharedPreferencesKey.accessToken);

      _hasSeenOnboarding = hasSeen;
      _isAuthenticated = token != null && token.isNotEmpty;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint('SplashProvider initialize error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Optional: Preload data after login check
  Future<void> preloadUserData() async {
    if (!_isAuthenticated) return;

    try {
      // Example:
      // final user = await UserApi.getProfile();
      // final properties = await PropertyApi.getMyProperties();
      // await NotificationService.init();
    } catch (e) {
      debugPrint('Preload failed (non-blocking): $e');
      // Don't block navigation on preload failure
    }
  }
}
