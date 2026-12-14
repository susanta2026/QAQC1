import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class AppTheme {
  // Industrial Quality Control Palette
  static const Color navyBlue = Color(0xFF0F2942);
  static const Color navyDark = Color(0xFF091B2C);
  static const Color navyLight = Color(0xFF1E4368);
  static const Color lightGray = Color(0xFFF4F6F9);
  static const Color borderGray = Color(0xFFD9E1E8);
  static const Color textDark = Color(0xFF1A2530);
  static const Color textMuted = Color(0xFF5C6B7A);

  // Status Colors
  static const Color statusAccept = Color(0xFF16A34A);
  static const Color statusReject = Color(0xFFDC2626);
  static const Color statusHold = Color(0xFFD97706);
  static const Color statusInProgress = Color(0xFF2563EB);
  static const Color statusPending = Color(0xFF6B7280);

  static Color colorForStatus(String status) {
    switch (status) {
      case AppConstants.statusAccept:
      case 'MATCH':
      case 'Complete':
        return statusAccept;
      case AppConstants.statusReject:
      case AppConstants.statusRepairRequired:
      case 'NOT MATCH':
      case 'Missing':
        return statusReject;
      case AppConstants.statusHold:
      case AppConstants.statusReinspectionRequired:
      case 'Needs Review':
      case 'NOT VERIFIED':
        return statusHold;
      case AppConstants.statusInProgress:
        return statusInProgress;
      default:
        return statusPending;
    }
  }

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: navyBlue,
        primary: navyBlue,
        secondary: navyLight,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: lightGray,
      appBarTheme: const AppBarTheme(
        backgroundColor: navyBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: navyBlue.withOpacity(0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: navyBlue,
            );
          }
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: navyBlue, size: 22);
          }
          return const IconThemeData(color: textMuted, size: 22);
        }),
      ),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0.5,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderGray, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: navyBlue, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: navyBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      dataTableTheme: const DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(Color(0xFFEBF0F5)),
        dividerThickness: 1,
      ),
    );
  }
}
