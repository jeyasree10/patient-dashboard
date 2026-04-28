import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../services/hospital_service.dart';
import '../services/theme.dart';
import '../services/app_state.dart';

import 'patient_dashboard.dart';

class HospitalsScreen extends StatefulWidget {
  final double userLatitude;
  final double userLongitude;
  final String emergencyType;

  const HospitalsScreen({
    super.key,
    required this.userLatitude,
    required this.userLongitude,
    required this.emergencyType,
  });

  @override
  State<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends State<HospitalsScreen> {
  final HospitalService _hospitalService = HospitalService();

  List<dynamic> hospitals = [];

  bool isLoading = true;

  double userLat = 0.0;
  double userLng = 0.0;

  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();

    userLat = widget.userLatitude;
    userLng = widget.userLongitude;

    startLiveTracking();
    loadHospitals();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  // =====================================================
  // LIVE LOCATION TRACKING
  // =====================================================

  void startLiveTracking() {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((position) {
      setState(() {
        userLat = position.latitude;
        userLng = position.longitude;
      });

      loadHospitals();
    });
  }

  // =====================================================
  // LOAD HOSPITALS
  // =====================================================

  Future<void> loadHospitals() async {
    try {
      final result = await _hospitalService.fetchNearbyHospitals(
        userLat,
        userLng,
      );

      setState(() {
        hospitals = result;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // =====================================================
  // OPEN DIRECTIONS
  // =====================================================

  Future<void> openDirections(
    double lat,
    double lon,
  ) async {
    final Uri url = Uri.parse(
      "https://www.openstreetmap.org/directions?engine=fossgis_osrm_car"
      "&route=$userLat,$userLng;$lat,$lon",
    );

    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }

  // =====================================================
  // BOOK APPOINTMENT (MAIN LOGIC)
  // =====================================================

  // lib/screens/hospitals_screen.dart
// ONLY replace bookAppointment() method

  void bookAppointment(String hospitalName) {
    final state = context.read<AppState>();

    state.bookHospitalAppointment(
      hospital: hospitalName,
      emergency: widget.emergencyType,
      desc: state.description,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Appointment requested at $hospitalName",
        ),
      ),
    );

    // IMPORTANT FIX:
    // Redirect to dashboard -> Status tab
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const PatientDashboard(
          initialIndex: 3,
        ),
      ),
    );
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nearest Hospitals"),
        backgroundColor: AppTheme.primaryRed,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: hospitals.length,
              itemBuilder: (context, index) {
                final hospital = hospitals[index];

                final tags = hospital["tags"] ?? {};

                final name = tags["name"] ?? "Hospital";

                final address = tags["addr:full"] ??
                    tags["addr:street"] ??
                    "Address not available";

                final lat = hospital["lat"]?.toDouble() ?? 0.0;

                final lon = hospital["lon"]?.toDouble() ?? 0.0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.local_hospital,
                              color: Colors.red,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(address),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  openDirections(lat, lon);
                                },
                                child: const Text("Directions"),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  bookAppointment(name);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryRed,
                                ),
                                child: const Text(
                                  "Appointment",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
