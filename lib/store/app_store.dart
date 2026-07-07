import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

class AppStore extends ChangeNotifier {
  static const String _onboardingKey = 'has_completed_onboarding';
  bool _hasCompletedOnboarding = false;
  bool _isInitialized = false;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    if (_isInitialized) return;
    
    _hasCompletedOnboarding = StorageService.getBool(_onboardingKey) ?? false;
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    await StorageService.setBool(_onboardingKey, true);
    notifyListeners();
  }
}
