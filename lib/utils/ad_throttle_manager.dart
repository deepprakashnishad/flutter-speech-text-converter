import 'dart:ui';

import '../widgets/interstitial_ad_manager.dart';
import 'config.dart';

class AdThrottleManager {
  static DateTime? _lastAdShownTime;

  static bool canShowAd() {
    if (_lastAdShownTime == null) return true;
    return DateTime.now().difference(_lastAdShownTime!) >= interstitialAdCoolingTime;
  }

  static void recordAdShown() {
    _lastAdShownTime = DateTime.now();
  }

  static void showInterstitialWithThrottle({
    required VoidCallback onProceed,
    VoidCallback? onAdFailedToShow
  }) {
    if (canShowAd()) {
      InterstitialAdManager.showAd(
        onAdDismissed: () {
          recordAdShown();
          onProceed();
        },
        onAdFailedToShow: () {
          onAdFailedToShow?.call();
          onProceed();
        },
      );
    } else {
      onProceed();
    }
  }
}
