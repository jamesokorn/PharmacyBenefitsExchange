import 'package:flutter/material.dart';

const int _darkNavyPrimaryValue = 0xFF1B2B34;
const MaterialColor darkNavy = MaterialColor(_darkNavyPrimaryValue, {
  50: Color(0xFFE1E8EB),
  100: Color(0xFFB3C3C9),
  200: Color(0xFF809BA5),
  300: Color(0xFF4D7281),
  400: Color(0xFF264D65),
  500: Color(_darkNavyPrimaryValue),
  600: Color(0xFF162B3A),
  700: Color(0xFF122833),
  800: Color(0xFF0E2230),
  900: Color(0xFF081B28),
});
const Color teal = Color(0xFF00A6A6);
const Color darkTeal = Color(0xFF007A7A);
const Color offWhite = Color(0xFFF5F7F9);
const Color lightBlue = Color(0xFFD0E6F7);
const Color skyBlue = Color(0xFF4AA8FF);
const Color lightGrey = Color(0xFFD3D3D3);
const Color coral = Color(0xFFFF6B6B);

const double kFsL = 20; // large
const double kFsM = 14; // medium
const double kFsS = 12; // small

ThemeData buildAppTheme() {
  return ThemeData(
    primarySwatch: darkNavy,
    scaffoldBackgroundColor: Colors.white,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: darkNavy),
      bodyLarge: TextStyle(color: darkNavy),
      titleMedium: TextStyle(color: darkNavy),
      titleLarge: TextStyle(color: darkNavy),
      bodySmall: TextStyle(color: darkNavy),
      labelSmall: TextStyle(color: darkNavy),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: offWhite,
      elevation: 0,
      iconTheme: IconThemeData(color: darkNavy),
      titleTextStyle: TextStyle(
        color: darkNavy, fontSize: 20, fontWeight: FontWeight.w600),
    ),
    colorScheme: ColorScheme.fromSwatch(primarySwatch: darkNavy)
        .copyWith(secondary: teal),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: skyBlue,
        foregroundColor: darkNavy,
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: lightGrey,
      disabledColor: lightGrey,
      selectedColor: skyBlue,
      secondarySelectedColor: skyBlue,
      padding: const EdgeInsets.all(4),
      labelStyle: const TextStyle(color: darkNavy),
      secondaryLabelStyle: const TextStyle(color: darkNavy),
      brightness: Brightness.light,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: darkNavy),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: darkNavy),
      ),
      prefixIconColor: darkNavy,
      suffixIconColor: darkNavy,
      iconColor: darkNavy,
    ),
  );
}