import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';

class PremiumService {
  Future<bool> isPremium() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(AppConstants.devPremiumKey) == true) return true;
    return prefs.getString(AppConstants.premiumTierKey) == 'premium';
  }

  Future<void> setDevPremium(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.devPremiumKey, enabled);
  }

  Future<void> setPremiumTier(PremiumTier tier) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.premiumTierKey,
      tier == PremiumTier.premium ? 'premium' : 'free',
    );
  }

  bool canCreateGoal(int currentCount) {
    return currentCount < AppConstants.freeGoalLimit;
  }

  bool canCreateVision(int currentCount) {
    return currentCount < AppConstants.freeVisionLimit;
  }

  Future<bool> checkPremiumOrLimit({
    required Future<bool> Function() isPremium,
    required int currentCount,
    required int freeLimit,
  }) async {
    if (await isPremium()) return true;
    return currentCount < freeLimit;
  }
}
