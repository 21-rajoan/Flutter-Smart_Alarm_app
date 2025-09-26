import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_switch/flutter_advanced_switch.dart';
import 'package:flutter_onboarding_alarm_app/common_widgets/custom_button.dart';
import 'package:flutter_onboarding_alarm_app/common_widgets/custom_text.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../constants/all_paddings.dart';
import '../../controllers/location_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final LocationController locationController = Get.find();

  List<Map<String, dynamic>> alarms = [];
  Timer? _timer;

  // Local notifications plugin instance
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> _requestNotificationPermission() async {
    if (await Permission.notification.isDenied) {
      final status = await Permission.notification.request();
      if (status.isDenied) {
        print('Notification permission denied');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _requestNotificationPermission();
    _startAlarmChecker();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _initializeNotifications() async {
    const AndroidInitializationSettings androidInitializationSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _stopAlarmSound(); // stop sound when notification tapped
      },
    );

  }


  void _startAlarmChecker() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      DateTime now = DateTime.now();

      for (var alarm in alarms) {
        if (alarm['enabled']) {
          final alarmTime = alarm['dateTime'];
          final difference = now.difference(alarmTime).inSeconds;

          if (difference >= 0 && difference < 2 && alarm['triggered'] != true) {
            _triggerAlarm(alarm['time']);
            setState(() {
              alarm['triggered'] = true;
            });
          }
        }
      }
    });
  }

  Future<void> _triggerAlarm(String time) async {
    await _playAlarmSound();
    await _showNotification(time);
  }

  Future<void> _playAlarmSound() async {
    await _audioPlayer.play(AssetSource('sounds/alarm_sound.mp3'));
    _audioPlayer.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> _stopAlarmSound() async {
    await _audioPlayer.stop();
  }

  Future<void> _showNotification(String time) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'alarm_channel_id',
      'Alarms',
      channelDescription: 'Channel for alarm notifications',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'Alarm',
      playSound: false, // Sound is played via AudioPlayer
      enableVibration: true,
      enableLights: true,
      color: Color(0xFF031E49),
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      0,
      'Alarm Ringing!',
      "It's $time now!",
      platformDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(AllPaddings.bodyPadding),
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF031E49), Color(0xFF03193A), Color(0xFF021124)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: "Selected Location",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(height: 10.h),

              Obx(() => CustomButton(
                contentAlignment: MainAxisAlignment.start,
                onPressed: () async {
                  bool success = await locationController.fetchLocation();
                  if (!success) {
                    Get.snackbar(
                      'Location Error',
                      'Failed to fetch location. Please try again.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                },
                icon: Icons.place_outlined,
                text: locationController.location.value ?? "Add your location",
                backgroundColor: AllColors.whiteColor.withOpacity(.08),
                padding: const EdgeInsets.all(AllPaddings.bodyPadding),
                borderRadius: 30.r,
                width: double.infinity,
                height: 60.h,
              )),

              SizedBox(height: 20.h),

              CustomText(
                text: "Alarms",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(height: 10.h),

              Expanded(
                child: alarms.isEmpty
                    ? Center(
                  child: CustomText(
                    text: "No alarms set yet",
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: AllColors.whiteColor.withOpacity(.6),
                    ),
                  ),
                )
                    : ListView.builder(
                  itemCount: alarms.length,
                  itemBuilder: (context, index) {
                    final alarm = alarms[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.all(AllPaddings.bodyPadding +2),
                      decoration: BoxDecoration(
                        color: AllColors.whiteColor.withOpacity(.08),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: alarm['time'],
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CustomText(
                                text: alarm['date'],
                                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                  color: AllColors.whiteColor.withOpacity(.7),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              AdvancedSwitch(
                                controller: alarm['switchController'],
                                height: 25,
                                width: 40,
                                activeColor: AllColors.primaryColor,
                                onChanged: (value) {
                                  setState(() {
                                    alarm['enabled'] = value;
                                    alarm['switchController'].value = value;
                                    alarm['triggered'] = false;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 20.h),
        child: SizedBox(
          height: 60.h,
          width: 60.h,
          child: FloatingActionButton(
            onPressed: _pickDateTime,
            backgroundColor: AllColors.primaryColor,
            shape: const CircleBorder(),
            child: Icon(Icons.add, size: 24.sp, color: AllColors.whiteColor),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Future<void> _pickDateTime() async {
    final DateTime now = DateTime.now();

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AllColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              timePickerTheme: TimePickerThemeData(
                backgroundColor: Colors.white,
                hourMinuteColor: Colors.grey.shade200,
                hourMinuteTextColor: Colors.black,
                dialBackgroundColor: Colors.grey.shade200,
                dialHandColor: AllColors.primaryColor,
                dayPeriodColor: Colors.grey.shade200,
                dayPeriodTextColor: Colors.black,
                entryModeIconColor: Colors.grey,
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null) {
        final selectedDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        final formattedTime =
            "${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}";

        final weekdayName = _weekdayName(selectedDateTime.weekday);
        final formattedDate =
            "$weekdayName, ${selectedDateTime.day} ${_monthName(selectedDateTime.month)} ${selectedDateTime.year}";

        setState(() {
          alarms.add({
            "time": formattedTime,
            "date": formattedDate,
            "dateTime": selectedDateTime,
            "enabled": true,
            "triggered": false,
            "switchController": ValueNotifier<bool>(true),
          });
        });
      }
    }
  }

  String _monthName(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }

  String _weekdayName(int weekday) {
    const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return days[weekday - 1];
  }
}
