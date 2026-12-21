import 'package:flutter/material.dart';

class MoneyMapColors {
  static const Color mainBackground = Color(0xFF090D19);
  static const Color secondaryBackground = Color(0xFF0C1221);
  static const Color cardBackground = Color(0xFF11182A);
  static const Color elevatedCard = Color(0xFF151E33);
  static const Color purpleAccent = Color(0xFF7C5CFC);
  static const Color emeraldAccent = Color(0xFF16A36E);
  static const Color darkPurpleAccent = Color(0xFF9878FF);
  static const Color darkEmeraldAccent = Color(0xFF42D69A);
  static const Color primaryText = Color(0xFFF3F5FB);
  static const Color secondaryText = Color(0xFF929DB2);
  static const Color border = Color(0xFF222D45);
  static const Color negativeStatus = Color(0xFFE11D48);
  static const Color darkNegativeStatus = Color(0xFFF87171);
}

class MoneyMapPalette {
  final bool isDark;
  final Color background;
  final Color secondaryBackground;
  final Color card;
  final Color elevated;
  final Color primaryText;
  final Color secondaryText;
  final Color border;
  final Color purple;
  final Color emerald;
  final Color negative;
  final Color warningBg;
  final Color warningBorder;
  final Color warningText;
  final Color dotGridColor;

  const MoneyMapPalette({
    required this.isDark,
    required this.background,
    required this.secondaryBackground,
    required this.card,
    required this.elevated,
    required this.primaryText,
    required this.secondaryText,
    required this.border,
    required this.purple,
    required this.emerald,
    required this.negative,
    required this.warningBg,
    required this.warningBorder,
    required this.warningText,
    required this.dotGridColor,
  });

  static const MoneyMapPalette light = MoneyMapPalette(
    isDark: false,
    background: Color(0xFFF4F7FB),
    secondaryBackground: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    elevated: Color(0xFFF1F5F9),
    primaryText: Color(0xFF0F172A),
    secondaryText: Color(0xFF64748B),
    border: Color(0xFFE2E8F0),
    purple: Color(0xFF6D5DF6),
    emerald: Color(0xFF10B981),
    negative: Color(0xFFE11D48),
    warningBg: Color(0xFFFEF3C7),
    warningBorder: Color(0xFFFDE68A),
    warningText: Color(0xFFB45309),
    dotGridColor: Color(0xFFDCE3EE),
  );

  static const MoneyMapPalette dark = MoneyMapPalette(
    isDark: true,
    background: MoneyMapColors.mainBackground,
    secondaryBackground: MoneyMapColors.secondaryBackground,
    card: MoneyMapColors.cardBackground,
    elevated: MoneyMapColors.elevatedCard,
    primaryText: MoneyMapColors.primaryText,
    secondaryText: MoneyMapColors.secondaryText,
    border: MoneyMapColors.border,
    purple: MoneyMapColors.darkPurpleAccent,
    emerald: MoneyMapColors.darkEmeraldAccent,
    negative: MoneyMapColors.darkNegativeStatus,
    warningBg: Color(0xFF2B2110),
    warningBorder: Color(0xFF6B4C16),
    warningText: Color(0xFFFBBF24),
    dotGridColor: Color(0xFF1B243B),
  );

  static MoneyMapPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class MoneyMapTheme {
  static ThemeData lightTheme() {
    const p = MoneyMapPalette.light;
    final colorScheme = ColorScheme.light(
      primary: p.purple,
      secondary: p.emerald,
      surface: p.card,
      error: p.negative,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: p.primaryText,
      outline: p.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.background,
      appBarTheme: AppBarTheme(
        backgroundColor: p.secondaryBackground,
        foregroundColor: p.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        labelStyle: TextStyle(color: p.secondaryText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.purple, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.secondaryBackground,
        elevation: 0,
        indicatorColor: p.emerald.withValues(alpha: 0.14),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? p.emerald : p.secondaryText,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? p.emerald : p.secondaryText,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    const p = MoneyMapPalette.dark;
    final colorScheme = ColorScheme.dark(
      primary: p.purple,
      secondary: p.emerald,
      surface: p.card,
      error: p.negative,
      onPrimary: Colors.white,
      onSecondary: const Color(0xFF062116),
      onSurface: p.primaryText,
      outline: p.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.background,
      appBarTheme: AppBarTheme(
        backgroundColor: p.secondaryBackground,
        foregroundColor: p.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.secondaryBackground,
        labelStyle: TextStyle(color: p.secondaryText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.purple, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.secondaryBackground,
        elevation: 0,
        indicatorColor: p.emerald.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? p.emerald : p.secondaryText,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? p.emerald : p.secondaryText,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.purple,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
    );
  }
}
