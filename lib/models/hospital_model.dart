// lib/models/hospital_model.dart

class HospitalModel {
  final String id;
  final String name;
  final String address;

  // Live location
  final double latitude;
  final double longitude;

  // Hospital availability
  final int availableBeds;
  final int icuBeds;
  final int oxygenBeds;

  final bool icuAvailable;
  final bool oxygenAvailable;

  // Contact details
  final String phone;

  // Emergency specialization
  final String emergencyType;

  // Rating
  final double rating;

  // Calculated dynamically from user location
  double? distanceKm;

  HospitalModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.availableBeds,
    required this.icuBeds,
    required this.oxygenBeds,
    required this.icuAvailable,
    required this.oxygenAvailable,
    required this.phone,
    required this.emergencyType,
    required this.rating,
    this.distanceKm,
  });
}
