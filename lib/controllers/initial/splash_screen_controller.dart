import 'package:get/get.dart';

import '../../routes/routs_names.dart';

class SplashScreenController extends GetxController with GetSingleTickerProviderStateMixin {
  RxBool animate = false.obs;
  RxDouble widgetOpacity = 0.0.obs;

  @override
  void onReady() {
    super.onReady();
    startAnimation();
  }

  Future startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300), () {
      widgetOpacity.value = 1;
    });
    await Future.delayed(const Duration(seconds: 2));

    Get.offNamed(RoutesName.home);
  }
}
