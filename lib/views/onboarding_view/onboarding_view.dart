import 'package:flutter/material.dart';
import 'package:flutter_onboarding_alarm_app/common_widgets/custom_button.dart';
import 'package:flutter_onboarding_alarm_app/common_widgets/custom_text_button.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_colors.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_paddings.dart';
import 'package:flutter_onboarding_alarm_app/controllers/onboarding_controller.dart';
import 'package:flutter_onboarding_alarm_app/views/location_view/location_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../common_widgets/custom_text.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final controller = OnboardingController();
  final PageController _pageController = PageController();

  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Navigate to location screen
  void _goToLocationScreen() {
    Get.offAll(() => LocationView()); // Clears previous screens
  }

  void _nextPage() {
    if (_currentPage < controller.onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // Go to location screen when onboarding finished
      _goToLocationScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AllColors.bgColor,
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: controller.onboardingPages.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Container(
                          height: height * 0.55,
                          width: width,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(25.r),
                              bottomRight: Radius.circular(25.r),
                            ),
                            image: DecorationImage(
                              image: AssetImage(
                                controller.onboardingPages[index].imageAsset,
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          right: 20.w,
                          top: 20.h,
                          child: SafeArea(
                            child: CustomTextButton(
                              text: "Skip",
                              onPressed:
                                  _goToLocationScreen, // <-- Go to location
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.all(AllPaddings.bodyPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomText(
                            text: controller.onboardingPages[index].title,
                            style: Theme.of(context).textTheme.displayMedium,
                            textAlign: TextAlign.start,
                          ),
                          SizedBox(height: 10.h),
                          CustomText(
                            text: controller.onboardingPages[index].description,
                            style: Theme.of(context).textTheme.bodyLarge!
                                .copyWith(
                                  color: AllColors.pTextColor.withOpacity(.7),
                                ),
                            textAlign: TextAlign.start,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 20.h),
            child: SmoothPageIndicator(
              controller: _pageController,
              count: controller.onboardingPages.length,
              effect: ExpandingDotsEffect(
                dotHeight: 8.h,
                dotWidth: 8.w,
                activeDotColor: AllColors.primaryColor,
                dotColor: Colors.grey.withOpacity(0.4),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AllPaddings.hPadding,
              vertical: AllPaddings.vPadding,
            ),
            child: CustomButton(
              padding: EdgeInsets.all(16),
              borderRadius: 20,
              onPressed: _nextPage,
              text: _currentPage == controller.onboardingPages.length - 1
                  ? "Get Started"
                  : "Next",
              width: double.infinity,
            ),
          ),
          SizedBox(height: height * .05),
        ],
      ),
    );
  }
}
