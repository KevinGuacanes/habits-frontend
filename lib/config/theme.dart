import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tema premium con soporte para modo claro y oscuro.
class AppTheme {
  // ─── Paleta compartida ───
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color secondary = Color(0xFF2DD4BF);
  static const Color secondaryDark = Color(0xFF14B8A6);
  static const Color accent = Color(0xFF38BDF8);
  static const Color success = Color(0xFF34D399);
  static const Color warning = Color(0xFFFBBF24);
  static const Color error = Color(0xFFF87171);

  static const List<Color> primaryGradient = [Color(0xFF6366F1), Color(0xFF818CF8)];
  static const List<Color> accentGradient = [Color(0xFF38BDF8), Color(0xFF2DD4BF)];
  static const List<Color> successGradient = [Color(0xFF34D399), Color(0xFF2DD4BF)];
  static const List<Color> dailyGradient = [Color(0xFF6366F1), Color(0xFF818CF8)];
  static const List<Color> weeklyGradient = [Color(0xFF38BDF8), Color(0xFF2DD4BF)];
  static const List<Color> deleteGradient = [Color(0xFFF87171), Color(0xFFEF4444)];
  static const List<Color> goldGradient = [Color(0xFFFBBF24), Color(0xFFF59E0B)];

  // ─── Colores Dark ───
  static const Color darkScaffold = Color(0xFF0A0E1A);
  static const Color darkCard = Color(0xFF121829);
  static const Color darkCardElevated = Color(0xFF1A2238);
  static const Color darkSurface = Color(0xFF222B42);
  static const Color darkText = Color(0xFFE2E8F0);
  static const Color darkTextSecondary = Color(0xFF8492A6);
  static const Color darkTextMuted = Color(0xFF556178);
  static const Color darkBorder = Color(0xFF1E293B);

  // ─── Colores Light ───
  static const Color lightScaffold = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightCardElevated = Color(0xFFF1F5F9);
  static const Color lightSurface = Color(0xFFE2E8F0);
  static const Color lightText = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // ─── Helpers dinámicos ───
  static Color scaffoldBg(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkScaffold : lightScaffold;
  static Color cardBg(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkCard : lightCard;
  static Color cardBgE(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkCardElevated : lightCardElevated;
  static Color surfaceHigh(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkSurface : lightSurface;
  static Color textPrimary(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkText : lightText;
  static Color textSec(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkTextSecondary : lightTextSecondary;
  static Color textMut(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkTextMuted : lightTextMuted;
  static Color border(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark ? darkBorder : lightBorder;

  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scaffold = isDark ? darkScaffold : lightScaffold;
    final card = isDark ? darkCard : lightCard;
    final cardE = isDark ? darkCardElevated : lightCardElevated;
    final txt = isDark ? darkText : lightText;
    final txtSec = isDark ? darkTextSecondary : lightTextSecondary;
    final txtMut = isDark ? darkTextMuted : lightTextMuted;
    final brd = isDark ? darkBorder : lightBorder;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: scaffold,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        secondary: secondary,
        surface: card,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: txt,
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20, fontWeight: FontWeight.w700, color: txt,
        ),
        iconTheme: IconThemeData(color: txt),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: brd),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardE,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: brd),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: brd),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: txtMut),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardE,
        contentTextStyle: TextStyle(color: txt),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardE,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 18, fontWeight: FontWeight.w600, color: txt,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: card,
        selectedItemColor: primary,
        unselectedItemColor: txtSec,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: cardE,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
