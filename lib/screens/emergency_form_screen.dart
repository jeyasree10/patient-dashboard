// lib/screens/emergency_form_screen.dart

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import 'admission_status_screen.dart';

class EmergencyFormScreen extends StatefulWidget {
  const EmergencyFormScreen({super.key});

  @override
  State<EmergencyFormScreen> createState() => _EmergencyFormScreenState();
}

class _EmergencyFormScreenState extends State<EmergencyFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _descriptionCtrl = TextEditingController();

  final TextEditingController _locationCtrl = TextEditingController();

  final TextEditingController _otherEmergencyCtrl = TextEditingController();

  String _selectedEmergency = "Accident";

  bool _loading = false;

  double latitude = 0.0;
  double longitude = 0.0;

  final List<String> _emergencyTypes = [
    "Accident",
    "Heart Attack",
    "Pregnancy",
    "Fracture",
    "Burn",
    "Stroke",
    "Chest Pain",
    "Breathing Problem",
    "High Fever",
    "Poisoning",
    "Food Poisoning",
    "Snake Bite",
    "Dog Bite",
    "Severe Bleeding",
    "Kidney Pain",
    "Diabetes Emergency",
    "Low BP",
    "High BP",
    "Asthma Attack",
    "Seizure",
    "Unconscious",
    "Head Injury",
    "Road Accident",
    "Electric Shock",
    "Allergic Reaction",
    "Emergency Surgery",
    "Other",
  ];

  @override
  void initState() {
    super.initState();
    _detectLocation();
  }

  // =====================================================
  // EXACT LIVE LOCATION
  // =====================================================

  Future<void> _detectLocation() async {
    try {
      setState(() {
        _locationCtrl.text = "Detecting exact live location...";
      });

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        setState(() {
          _locationCtrl.text = "Please enable location services";
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          setState(() {
            _locationCtrl.text = "Location permission denied";
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationCtrl.text = "Location permanently denied";
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      latitude = position.latitude;
      longitude = position.longitude;

      final url = Uri.parse(
        "https://nominatim.openstreetmap.org/reverse"
        "?format=json"
        "&lat=$latitude"
        "&lon=$longitude"
        "&zoom=18"
        "&addressdetails=1",
      );

      final response = await http.get(
        url,
        headers: {
          "User-Agent": "med_emergency_app",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final address = data["address"];

        final exactLocation = "${address["road"] ?? ""}, "
                "${address["suburb"] ?? ""}, "
                "${address["city"] ?? address["town"] ?? ""}, "
                "${address["state"] ?? ""}"
            .trim();

        setState(() {
          _locationCtrl.text = exactLocation;
        });
      } else {
        setState(() {
          _locationCtrl.text = "Unable to fetch exact address";
        });
      }
    } catch (e) {
      setState(() {
        _locationCtrl.text = "Error detecting location";
      });
    }
  }

  // =====================================================
  // SUBMIT REPORT
  // =====================================================

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (latitude == 0.0 || longitude == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please wait, location is loading...",
          ),
        ),
      );
      return;
    }

    String finalEmergency = _selectedEmergency;

    if (_selectedEmergency == "Other") {
      finalEmergency = _otherEmergencyCtrl.text.trim();

      if (finalEmergency.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Please enter emergency type",
            ),
          ),
        );
        return;
      }
    }

    setState(() {
      _loading = true;
    });

    // SAVE TO REAL APP STATE
    context.read<AppState>().submitEmergencyReport(
          emergency: finalEmergency,
          desc: _descriptionCtrl.text.trim(),
          location: _locationCtrl.text.trim(),
          lat: latitude,
          lng: longitude,
        );

    setState(() {
      _loading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Emergency Report Submitted Successfully",
        ),
      ),
    );

    // REDIRECT TO PATIENT STATUS SCREEN
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdmissionStatusScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _locationCtrl.dispose();
    _otherEmergencyCtrl.dispose();
    super.dispose();
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Emergency Report",
        ),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedEmergency,
                decoration: const InputDecoration(
                  labelText: "Emergency Type",
                  border: OutlineInputBorder(),
                ),
                items: _emergencyTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedEmergency = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedEmergency == "Other")
                Column(
                  children: [
                    TextFormField(
                      controller: _otherEmergencyCtrl,
                      decoration: const InputDecoration(
                        labelText: "Enter Emergency Type",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              TextFormField(
                controller: _descriptionCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Describe Injury / Disease",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter description";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: "Live Location",
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(
                    Icons.location_on,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.my_location,
                    ),
                    onPressed: _detectLocation,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 14,
                        ),
                      ),
                      child: const Text(
                        "Submit Emergency Report",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
