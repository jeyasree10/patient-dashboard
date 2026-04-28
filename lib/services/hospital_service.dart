// lib/services/hospital_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

class HospitalService {
  Future<List<dynamic>> fetchNearbyHospitals(
    double latitude,
    double longitude,
  ) async {
    final url = Uri.parse(
      "https://overpass-api.de/api/interpreter?data=[out:json];node(around:5000,$latitude,$longitude)[amenity=hospital];out;",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["elements"] ?? [];
    } else {
      throw Exception("Failed to fetch hospitals");
    }
  }
}
