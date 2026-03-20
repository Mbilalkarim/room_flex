import 'package:flutter/material.dart';

import '../../../../configs/resources/const/shared_pref_keys.dart';
import '../../../../configs/utils/shared_prefs.dart';

class OnboardingProvider extends ChangeNotifier {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  int get currentPage => _currentPage;
  PageController get pageController => _pageController;

  void setCurrentPage(int value) {
    _currentPage = value;
    notifyListeners();
  }

  void setPage(int page) {
    _currentPage = page;
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
    notifyListeners();
  }

  void nextPage() {
    if (_currentPage < 2) {
      setPage(_currentPage + 1);
    }
  }

  /// Mark onboarding as completed and save to SharedPreferences
  Future<void> completeOnboarding() async {
    await SharedPrefs.setBool(
      SharedPreferencesKey.hasCompletedOnboarding,
      true,
    );
    notifyListeners();
  }

  /// Skip to the last page
  void skipToEnd() {
    setPage(2);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
