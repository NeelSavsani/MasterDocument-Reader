import 'package:shared_preferences/shared_preferences.dart';

class OnboardingService {
  OnboardingService._();

  static const _completedKey = 'onboarding_completed';
  static const _flowStartedKey = 'onboarding_flow_started';

  static Future<bool> hasCompletedOnboarding() async {
    final preferences = SharedPreferencesAsync();
    final completed = await preferences.getBool(_completedKey);
    if (completed != null) return completed;

    // Older app builds had no onboarding flag. Treat known existing app data
    // as proof that the user has already completed the old startup flow.
    if (await preferences.getBool(_flowStartedKey) ?? false) return false;
    final hasLegacyAppData =
        (await preferences.getBool('all_files_access_request_shown') ??
            false) ||
        (await preferences.getString('recent_documents_v1')) != null ||
        (await preferences.getString('bookmarked_documents_v1')) != null;
    if (hasLegacyAppData) {
      await markCompleted();
      return true;
    }
    return false;
  }

  static Future<void> markStarted() =>
      SharedPreferencesAsync().setBool(_flowStartedKey, true);

  static Future<void> markCompleted() =>
      SharedPreferencesAsync().setBool(_completedKey, true);
}
