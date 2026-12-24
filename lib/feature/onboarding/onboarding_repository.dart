import 'package:shared_preferences/shared_preferences.dart';

class OnboardingRepository {
  final SharedPreferences _prefs;

  OnboardingRepository(this._prefs);

  static const _key = 'onboarding_completed';

  bool get isCompleted => _prefs.getBool(_key) ?? false;

  Future<void> markCompleted() => _prefs.setBool(_key, true);
}
