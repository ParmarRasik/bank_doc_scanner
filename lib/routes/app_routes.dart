
import 'package:bank_doc_scanner/routes/routs_names.dart';
import 'package:bank_doc_scanner/views/home/scanner_home_screen.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

import '../controllers/controller_bindings.dart';
import '../views/initial/splashscreen.dart';

class AppRoutes {
  static const initial = RoutesName.splash;

  static final routes = [
    GetPage(
      name: RoutesName.splash,
      page: () => const SplashScreen(),
      binding: SplashControllerBinding(),
    ),
    GetPage(
      name: RoutesName.home,
      page: () => const ScannerHomeScreen(),
      binding: HomeControllerBinding(),
    ),
  ];
}
