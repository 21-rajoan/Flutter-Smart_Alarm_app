import 'package:flutter/material.dart';
import 'package:flutter_onboarding_alarm_app/common_widgets/custom_button.dart';
import 'package:flutter_onboarding_alarm_app/common_widgets/custom_text.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_colors.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_images.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_paddings.dart';
import 'package:flutter_onboarding_alarm_app/views/home_view/home_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

import '../../controllers/location_controller.dart';

class LocationView extends StatefulWidget {
  const LocationView({super.key});

  @override
  State<LocationView> createState() => _LocationViewState();
}

class _LocationViewState extends State<LocationView> {
  final LocationController locationController = Get.find();
  String? _locationText = "Use Current Location";
  bool _isFetching = false;

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isFetching = true;
      _locationText = "Fetching location...";
    });

    try {
      // Ask for permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        locationController.clearLocation();
        setState(() {
          _locationText = "Permission Denied";
        });
        Get.off(() => const HomeView());
        return;
      }

      if (permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse) {
        // Fetch location
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        final fetchedLocation =
            "Lat: ${position.latitude.toStringAsFixed(4)}, Lon: ${position.longitude.toStringAsFixed(4)}";

        // Set in controller
        locationController.setLocation(fetchedLocation);

        // Go to HomeView
        Get.off(() => const HomeView());
      } else {
        locationController.clearLocation();
        setState(() {
          _locationText = "Location permission not granted.";
        });
        Get.off(() => const HomeView());
      }
    } catch (e) {
      locationController.clearLocation();
      setState(() {
        _locationText = "Failed to get location.";
      });
      Get.off(() => const HomeView());
    } finally {
      setState(() {
        _isFetching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        padding: const EdgeInsets.all(AllPaddings.bodyPadding),
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF031E49),
              Color(0xFF03193A),
              Color(0xFF021124),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomText(
                text: "Welcome! Your Smart Travel Alarm",
                style: Theme.of(context).textTheme.displayMedium,
              ),
              SizedBox(height: 10.h),
              CustomText(
                text: "Stay on schedule and enjoy every moment of your journey.",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              SizedBox(height: 30.h),
              Image.asset(AllImages.locationScreenPng),
              SizedBox(height: 30.h),

              // 🔘 Use Current Location Button
              CustomButton(
                onPressed: _isFetching ? (){} : _getCurrentLocation,
                text: _locationText!,
                trailingIcon: Icons.place_outlined,
                backgroundColor: Colors.transparent,
                borderSide: true,
                borderRadius: 20,
                width: double.infinity,
              ),
              SizedBox(height: 20.h),

              // Optional manual navigation (if needed)
              CustomButton(
                onPressed: () {
                  Get.off(() => const HomeView());
                },
                borderRadius: 20,
                text: "Go to Home without location",
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
