import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/app_state.dart';

import 'screens/login_screen.dart';
import 'screens/hospitals_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MedEmergencyApp(),
    ),
  );
}

class MedEmergencyApp extends StatelessWidget {
  const MedEmergencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedEmergency',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.red,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      ),
      home: const LoginScreen(),
      routes: {
        '/hospitals': (context) => HospitalsScreen(
              userLatitude: 19.0760,
              userLongitude: 72.8777,
              emergencyType: "Emergency",
            ),
      },
    );
  }
}
