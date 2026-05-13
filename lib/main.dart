import 'package:bank_doc_scanner/resources/color_code.dart';
import 'package:bank_doc_scanner/routes/app_routes.dart';
import 'package:bank_doc_scanner/utils/utils_methods.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Bank Doc Scanner',
      theme: ThemeData(
        primaryColor: ColorCode.primaryColor,
        primarySwatch: ColorCode.white.toMaterialColor(),
        colorScheme: ColorScheme.fromSeed(
          primary: ColorCode.primaryColor,
          seedColor: ColorCode.white,
          surfaceTint: ColorCode.white,
        ),
        popupMenuTheme: PopupMenuThemeData(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.initial,
      getPages: AppRoutes.routes,
    );
  }
}
