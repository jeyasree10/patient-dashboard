// lib/services/theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryRed = Color(0xFFD32F2F);
  static const Color primaryRedLight = Color(0xFFFF6659);
  static const Color primaryRedDark = Color(0xFF9A0007);
  static const Color accentBlue = Color(0xFF1565C0);
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color cardWhite = Colors.white;
  static const Color successGreen = Color(0xFF2E7D32);
  static const Color warningOrange = Color(0xFFE65100);

  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryRed,
          primary: primaryRed,
          secondary: accentBlue,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryRed,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryRed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          selectedItemColor: primaryRed,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 8,
        ),
      );
}

const List<String> emergencyTypes = [
  'Accident',
  'Heart Problem',
  'Breathing Difficulty',
  'Fever',
  'Surgery',
  'Trauma',
  'Pregnancy',
  'Poisoning',
  'Others',
];

const List<String> bloodGroups = [
  'A+',
  'A-',
  'B+',
  'B-',
  'AB+',
  'AB-',
  'O+',
  'O-'
];

const List<String> genders = ['Male', 'Female', 'Other'];

const List<String> criticalSymptoms = [
  'Chest Pain',
  'Breathing Difficulty',
  'Severe Injury',
  'Heavy Bleeding',
  'High Fever',
  'Unconscious',
  'Low Oxygen Level',
];

Color statusColor(String status) {
  switch (status) {
    case 'accepted':
      return Colors.blue;
    case 'admitted':
      return Colors.green;
    case 'discharged':
      return Colors.purple;
    case 'rejected':
      return Colors.red;
    default:
      return Colors.orange;
  }
}

IconData statusIcon(String status) {
  switch (status) {
    case 'accepted':
      return Icons.check_circle;
    case 'admitted':
      return Icons.local_hospital;
    case 'discharged':
      return Icons.exit_to_app;
    case 'rejected':
      return Icons.cancel;
    default:
      return Icons.hourglass_empty;
  }
}
