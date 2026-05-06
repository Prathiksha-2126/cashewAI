import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ThemeService {
  // CashewAI Color Palette
  static const Color _creamBg = Color(0xFFFDF6F0);
  static const Color _peachLight = Color(0xFFFFE4D6);
  static const Color _peachContainer = Color(0xFFFFEDE6);
  static const Color _brownDark = Color(0xFF3D2914);
  static const Color _brownText = Color(0xFF5C4033);
  static const Color _goldAccent = Color(0xFFD4A017);
  static const Color _goldDark = Color(0xFFB8860B);
  static const Color _mintGreen = Color(0xFFB8E0D2);
  static const Color _mintDark = Color(0xFF2D6A4F);
  static const Color _darkRed = Color(0xFF8B0000);
  static const Color _creamYellow = Color(0xFFFEE5B1);
  static const Color _darkBg = Color(0xFF1A1A1A);
  static const Color _waterBlue = Color(0xFF4A90D9);

  // Getters for colors
  static Color get creamBg => _creamBg;
  static Color get peachLight => _peachLight;
  static Color get peachContainer => _peachContainer;
  static Color get brownDark => _brownDark;
  static Color get brownText => _brownText;
  static Color get goldAccent => _goldAccent;
  static Color get goldDark => _goldDark;
  static Color get mintGreen => _mintGreen;
  static Color get mintDark => _mintDark;
  static Color get darkRed => _darkRed;
  static Color get creamYellow => _creamYellow;
  static Color get darkBg => _darkBg;
  static Color get waterBlue => _waterBlue;

  // Text Styles
  static TextStyle get headingStyle => GoogleFonts.manrope(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: _brownDark,
  );

  static TextStyle get subheadingStyle => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: _brownDark,
  );

  static TextStyle get bodyStyle => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: _brownText,
  );

  static TextStyle get captionStyle => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: _brownText.withOpacity(0.7),
  );

  static TextStyle get buttonStyle => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // Dark theme text styles
  static TextStyle get darkHeadingStyle => GoogleFonts.manrope(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: Colors.white,
  );

  static TextStyle get darkSubheadingStyle => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  static TextStyle get darkBodyStyle => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: Colors.white.withOpacity(0.9),
  );

  // Card Decorations
  static BoxDecoration get primaryCardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static BoxDecoration get secondaryCardDecoration => BoxDecoration(
    color: _peachContainer,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: _peachLight.withOpacity(0.5),
      width: 1,
    ),
  );

  static BoxDecoration get darkCardDecoration => BoxDecoration(
    color: _darkBg.withOpacity(0.8),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: _goldAccent.withOpacity(0.3),
      width: 1,
    ),
  );

  // Button Styles
  static ButtonStyle get primaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: _goldAccent,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  );

  static ButtonStyle get secondaryButtonStyle => ElevatedButton.styleFrom(
    backgroundColor: _mintGreen,
    foregroundColor: _mintDark,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  );

  static ButtonStyle get outlineButtonStyle => OutlinedButton.styleFrom(
    foregroundColor: _goldAccent,
    side: BorderSide(color: _goldAccent, width: 2),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  );

  // Input Decoration
  static InputDecoration get primaryInputDecoration => InputDecoration(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _peachLight),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _peachLight),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _goldAccent, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: _darkRed, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );

  // AppBar Theme
  static AppBarTheme get lightAppBarTheme => AppBarTheme(
    backgroundColor: _creamBg,
    foregroundColor: _brownDark,
    elevation: 0,
    titleTextStyle: subheadingStyle,
    iconTheme: IconThemeData(color: _brownDark),
  );

  static AppBarTheme get darkAppBarTheme => AppBarTheme(
    backgroundColor: _darkBg,
    foregroundColor: Colors.white,
    elevation: 0,
    titleTextStyle: darkSubheadingStyle,
    iconTheme: const IconThemeData(color: Colors.white),
  );

  // Bottom Navigation Bar Theme
  static BottomNavigationBarThemeData get bottomNavTheme => BottomNavigationBarThemeData(
    backgroundColor: _creamBg,
    selectedItemColor: _goldAccent,
    unselectedItemColor: _brownText.withOpacity(0.5),
    type: BottomNavigationBarType.fixed,
    elevation: 0,
    selectedLabelStyle: captionStyle.copyWith(color: _goldAccent),
    unselectedLabelStyle: captionStyle,
  );

  // Responsive Breakpoints
  static bool isMobile(BuildContext context) => MediaQuery.of(context).size.width < 600;
  static bool isTablet(BuildContext context) => MediaQuery.of(context).size.width >= 600 && MediaQuery.of(context).size.width < 1200;
  static bool isDesktop(BuildContext context) => MediaQuery.of(context).size.width >= 1200;

  // Responsive Padding
  static EdgeInsets getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return const EdgeInsets.all(16);
    if (width < 1200) return const EdgeInsets.all(24);
    return const EdgeInsets.all(32);
  }

  // Responsive Font Sizes
  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return baseSize;
    if (width < 1200) return baseSize * 1.1;
    return baseSize * 1.2;
  }
}
