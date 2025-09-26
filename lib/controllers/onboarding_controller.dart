import 'package:flutter_onboarding_alarm_app/constants/all_images.dart';
import 'package:flutter_onboarding_alarm_app/models/onboarding_info.dart';

class OnboardingController {
  List<OnboardingInfo> onboardingPages = [
    OnboardingInfo(
      AllImages.onboard1Png,
      'Discover the world, one journey at a time.',
      'From hidden gems to iconic destinations, we make travel simple, inspiring, and unforgettable. Start your next adventure today.',
    ),
    OnboardingInfo(
      AllImages.onboard2Png,
      'Explore new horizons, one step at a time.',
      'Every trip holds a story waiting to be lived. Let us guide you to experiences that inspire, connect, and last a lifetime.',
    ),
    OnboardingInfo(
      AllImages.onboard3Png,
      'See the beauty, one journey at a time.',
      'Travel made simple and exciting—discover places you’ll love and moments you’ll never forget.',
    ),
  ];
}
