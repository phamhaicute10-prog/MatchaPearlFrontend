import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color creamBackground = Color(0xFFFDFBF4); // Nền màu kem
  static const Color sidebarBackground = Color(0xFFF4F0E6); // Màu nền sidebar tối hơn chút
  static const Color darkBrown = Color(0xFF5C4D4D); // Chữ / Icon màu nâu sẫm
  static const Color lightBrown = Color(0xFF8A7C7C); // Chữ phụ màu nâu nhạt
  static const Color greenHighlight = Color(0xFF008000); // Xanh lá
  static const Color darkGreen = Color(0xFF1E8449); // Xanh lá đậm
  
  static const Color orangeAccent = Color(0xFFF39C12); // Cam nhấn
  static const Color primaryPurple = Color(0xFF4B49AC); // Tím admin
  static const Color white = Colors.white;

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: greenHighlight,
      scaffoldBackgroundColor: creamBackground,
      colorScheme: const ColorScheme.light(
        primary: greenHighlight,
        secondary: darkBrown,
        surface: white,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: darkBrown,
        displayColor: darkBrown,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBackground,
        elevation: 0,
        iconTheme: IconThemeData(color: darkBrown),
        titleTextStyle: TextStyle(
          color: darkBrown,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      iconTheme: const IconThemeData(color: darkBrown),
    );
  }
}
