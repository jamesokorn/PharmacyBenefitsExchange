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

const double kFsL = 20; // large
const double kFsM = 14; // medium
const double kFsS = 12; // small

ThemeData buildAppTheme() {
  return ThemeData(
    primarySwatch: darkNavy,
    scaffoldBackgroundColor: offWhite,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: darkNavy),
      bodyLarge: TextStyle(color: darkNavy),
      titleMedium: TextStyle(color: Color(0xFF5A7B81)),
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
  );
}