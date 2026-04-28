// lib/screens/patient_dashboard.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';

import 'emergency_form_screen.dart';
import 'hospitals_screen.dart';
import 'chatbot_screen.dart';
import 'admission_status_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class PatientDashboard extends StatefulWidget {
  final int initialIndex;

  const PatientDashboard({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<PatientDashboard> createState() => _PatientDashboardState();
}

class _PatientDashboardState extends State<PatientDashboard> {
  late int _selectedIndex;

  late final List<Widget> _pages;

  final List<String> _titles = [
    "Emergency Report",
    "Nearest Hospitals",
    "Chatbot",
    "Status",
    "Profile",
  ];

  @override
  void initState() {
    super.initState();

    // IMPORTANT FIX
    _selectedIndex = widget.initialIndex;

    _pages = [
      const EmergencyFormScreen(),
      HospitalsScreen(
        userLatitude: 19.0760,
        userLongitude: 72.8777,
        emergencyType: "Emergency",
      ),
      const ChatbotScreen(),
      const AdmissionStatusScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;

    return Scaffold(
      body: Row(
        children: [
          // =====================================
          // LEFT SIDEBAR
          // =====================================

          Container(
            width: 260,
            color: Colors.red,
            child: Column(
              children: [
                const SizedBox(height: 30),
                const Icon(
                  Icons.local_hospital,
                  color: Colors.white,
                  size: 40,
                ),
                const SizedBox(height: 10),
                const Text(
                  "MedEmergency",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Welcome, ${user?.fullName.split(' ').first ?? ''}",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 40),
                _sidebarItem(
                  icon: Icons.emergency,
                  title: "Emergency Report",
                  index: 0,
                ),
                _sidebarItem(
                  icon: Icons.local_hospital,
                  title: "Hospitals",
                  index: 1,
                ),
                _sidebarItem(
                  icon: Icons.chat_bubble,
                  title: "Chatbot",
                  index: 2,
                ),
                _sidebarItem(
                  icon: Icons.assignment,
                  title: "Status",
                  index: 3,
                ),
                _sidebarItem(
                  icon: Icons.person,
                  title: "Profile",
                  index: 4,
                ),
                const Spacer(),
                const Divider(
                  color: Colors.white30,
                  thickness: 1,
                ),
                ListTile(
                  leading: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),
                  title: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    context.read<AppState>().logout();

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // =====================================
          // RIGHT MAIN CONTENT
          // =====================================

          Expanded(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  color: Colors.white,
                  child: Text(
                    _titles[_selectedIndex],
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: _pages[_selectedIndex],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // SIDEBAR ITEM
  // =====================================

  Widget _sidebarItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final bool isSelected = _selectedIndex == index;

    return ListTile(
      leading: Icon(
        icon,
        color: Colors.white,
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
      ),
      tileColor: isSelected ? Colors.red.shade700 : Colors.red,
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
    );
  }
}
