// lib/screens/live_map_screen.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LiveMapScreen extends StatefulWidget {
  final double userLat;
  final double userLng;
  final double hospitalLat;
  final double hospitalLng;
  final String hospitalName;

  const LiveMapScreen({
    super.key,
    required this.userLat,
    required this.userLng,
    required this.hospitalLat,
    required this.hospitalLng,
    required this.hospitalName,
  });

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  double userLat = 0.0;
  double userLng = 0.0;

  List<LatLng> routePoints = [];

  String distanceText = "Calculating...";
  String etaText = "Calculating...";
  String nextInstruction = "Loading navigation...";

  StreamSubscription<Position>? _positionStream;

  @override
  void initState() {
    super.initState();

    userLat = widget.userLat;
    userLng = widget.userLng;

    _startLiveTracking();
    _fetchRoute();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  // =====================================================
  // LIVE USER LOCATION TRACKING
  // =====================================================

  void _startLiveTracking() {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      setState(() {
        userLat = position.latitude;
        userLng = position.longitude;
      });

      // refresh route when user moves
      _fetchRoute();
    });
  }

  // =====================================================
  // FETCH ROUTE FROM OSRM API
  // =====================================================

  Future<void> _fetchRoute() async {
    final url = "https://router.project-osrm.org/route/v1/driving/"
        "$userLng,$userLat;"
        "${widget.hospitalLng},${widget.hospitalLat}"
        "?overview=full&geometries=geojson&steps=true";

    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) return;

      final data = json.decode(response.body);

      if (data["routes"] == null || data["routes"].isEmpty) {
        return;
      }

      final route = data["routes"][0];

      final geometry = route["geometry"]["coordinates"] as List;

      final steps = route["legs"][0]["steps"] as List;

      final distanceMeters = (route["distance"] ?? 0).toDouble();

      List<LatLng> points = geometry.map<LatLng>((point) {
        return LatLng(
          point[1],
          point[0],
        );
      }).toList();

      // =====================================================
      // ONLY NEXT STEP (NOT FULL LONG LIST)
      // =====================================================

      String instruction = "Continue straight";

      if (steps.isNotEmpty) {
        final firstStep = steps[0];

        final modifier = firstStep["maneuver"]["modifier"] ?? "straight";

        final stepDistance = (firstStep["distance"] ?? 0).toDouble();

        if (stepDistance < 1000) {
          instruction =
              "Turn $modifier after ${stepDistance.toStringAsFixed(0)} m";
        } else {
          instruction =
              "Turn $modifier after ${(stepDistance / 1000).toStringAsFixed(1)} km";
        }
      }

      // =====================================================
      // TIME FIX → SHOW IN MINUTES
      // =====================================================

      final distanceKm = distanceMeters / 1000;

      // realistic average city ambulance speed
      const double speedKmPerHour = 30;

      final timeInHours = distanceKm / speedKmPerHour;

      final int timeInMinutes = (timeInHours * 60).round();

      setState(() {
        routePoints = points;

        distanceText = "Distance: ${distanceKm.toStringAsFixed(1)} km";

        // fixed proper ETA
        etaText = "ETA: $timeInMinutes mins";

        nextInstruction = instruction;
      });
    } catch (e) {
      print("Route fetch error: $e");
    }
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hospitalName),
      ),
      body: Column(
        children: [
          // =========================================
          // DISTANCE + ETA
          // =========================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 16,
            ),
            child: Column(
              children: [
                Text(
                  distanceText,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  etaText,
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),

          // =========================================
          // ONLY NEXT STEP
          // =========================================

          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.navigation,
                  color: Colors.red,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nextInstruction,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // =========================================
          // MAP
          // =========================================

          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(
                  userLat,
                  userLng,
                ),
                initialZoom: 14,
              ),
              children: [
                // MAP TILE
                TileLayer(
                  urlTemplate:
                      "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  subdomains: const ['a', 'b', 'c'],
                ),

                // ROUTE LINE
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 6,
                      color: Colors.blue,
                    ),
                  ],
                ),

                // USER + HOSPITAL MARKERS
                MarkerLayer(
                  markers: [
                    // USER
                    Marker(
                      point: LatLng(
                        userLat,
                        userLng,
                      ),
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.person_pin_circle,
                        color: Colors.blue,
                        size: 42,
                      ),
                    ),

                    // HOSPITAL
                    Marker(
                      point: LatLng(
                        widget.hospitalLat,
                        widget.hospitalLng,
                      ),
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.local_hospital,
                        color: Colors.red,
                        size: 42,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
