import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/initial/splash_screen_controller.dart';
import '../../resources/color_code.dart';

class SplashScreen extends GetView<SplashScreenController> {
  const SplashScreen({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorCode.bgColor,
      body: Obx(()=> AnimatedOpacity(
          opacity: controller.widgetOpacity.value,
          duration: const Duration(seconds: 3),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.asset("assets/images/app_logo.png", height: 280, width: 280),
              ),
            ),
          ),
        ),
      ),
    );
  }
}