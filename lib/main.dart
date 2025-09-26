import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_colors.dart';
import 'package:flutter_onboarding_alarm_app/views/onboarding_view/onboarding_view.dart';
import 'package:get/get.dart';

import 'controllers/location_controller.dart';

void main() {
  Get.put(LocationController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812), // iPhone X base size
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Smart Alarm App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            // ---------- 📝 Responsive Text Theme ----------
            textTheme: TextTheme(
              displayLarge: TextStyle(
                fontSize: 32.sp, // Large title
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              displayMedium: TextStyle(
                fontSize: 28.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              headlineMedium: TextStyle(
                fontSize: 22.sp, // Section titles
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              bodyLarge: TextStyle(
                fontSize: 16.sp, // Regular body text
                color: AllColors.pTextColor,
              ),
              bodyMedium: TextStyle(
                fontSize: 14.sp,
                color: AllColors.pTextColor,
              ),
              titleLarge: TextStyle(
                fontSize: 16.sp, // Buttons
                fontWeight: FontWeight.w600,
                color: AllColors.pTextColor,
              ),
              titleMedium: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AllColors.pTextColor,
              ),
              labelLarge: TextStyle(
                fontSize: 16.sp, // Buttons
                fontWeight: FontWeight.w600,
                color: AllColors.pTextColor,
              ),
              labelMedium: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AllColors.pTextColor,
              ),
            ),
          ),
          home: child,
        );
      },
      child: OnboardingPage(),
    );
  }
}
