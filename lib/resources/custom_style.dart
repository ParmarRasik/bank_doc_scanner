import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'color_code.dart';

class CustomStyle {

  static var appbarTitle = GoogleFonts.poppins(
    color: ColorCode.primaryColor,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
  static var headingText = GoogleFonts.poppins(
    color: ColorCode.primaryColor,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static var normalText = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: ColorCode.primaryColor,
  );

  static var scannerTitle = GoogleFonts.poppins(
    color: ColorCode.primaryColor,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static var scannerBody = GoogleFonts.poppins(
    color: ColorCode.primaryColor,
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  static var scannerFieldLabel = GoogleFonts.poppins(
    color: ColorCode.fieldLabelColor,
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  static var scannerFieldValue = GoogleFonts.poppins(
    color: ColorCode.primaryColor,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static var scannerButtonText = GoogleFonts.poppins(
    color: ColorCode.white,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
}
