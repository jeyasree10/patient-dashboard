// lib/models/models.dart

class UserModel {
  final String id;
  final String fullName;
  final int age;
  final String gender;
  final String mobileNumber;
  final String address;
  final String emergencyContact;
  final String bloodGroup;
  final String email;
  final String role; // 'patient' or 'admin'

  UserModel({
    required this.id,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.mobileNumber,
    required this.address,
    required this.emergencyContact,
    required this.bloodGroup,
    required this.email,
    this.role = 'patient',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'age': age,
        'gender': gender,
        'mobileNumber': mobileNumber,
        'address': address,
        'emergencyContact': emergencyContact,
        'bloodGroup': bloodGroup,
        'email': email,
        'role': role,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'],
        fullName: map['fullName'],
        age: map['age'],
        gender: map['gender'],
        mobileNumber: map['mobileNumber'],
        address: map['address'],
        emergencyContact: map['emergencyContact'],
        bloodGroup: map['bloodGroup'],
        email: map['email'],
        role: map['role'] ?? 'patient',
      );
}

class EmergencyReport {
  final String id;
  final String patientId;
  final String patientName;
  final String emergencyType;
  final String description;
  final String location;
  final double? latitude;
  final double? longitude;
  final String status; // 'pending', 'accepted', 'rejected', 'admitted', 'discharged'
  final DateTime createdAt;
  final String? documentUrl;
  final List<String> currentSymptoms;

  EmergencyReport({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.emergencyType,
    required this.description,
    required this.location,
    this.latitude,
    this.longitude,
    this.status = 'pending',
    required this.createdAt,
    this.documentUrl,
    this.currentSymptoms = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'emergencyType': emergencyType,
        'description': description,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'documentUrl': documentUrl,
        'currentSymptoms': currentSymptoms,
      };

  factory EmergencyReport.fromMap(Map<String, dynamic> map) => EmergencyReport(
        id: map['id'],
        patientId: map['patientId'],
        patientName: map['patientName'],
        emergencyType: map['emergencyType'],
        description: map['description'],
        location: map['location'],
        latitude: map['latitude'],
        longitude: map['longitude'],
        status: map['status'] ?? 'pending',
        createdAt: DateTime.parse(map['createdAt']),
        documentUrl: map['documentUrl'],
        currentSymptoms: List<String>.from(map['currentSymptoms'] ?? []),
      );

  EmergencyReport copyWith({String? status}) => EmergencyReport(
        id: id,
        patientId: patientId,
        patientName: patientName,
        emergencyType: emergencyType,
        description: description,
        location: location,
        latitude: latitude,
        longitude: longitude,
        status: status ?? this.status,
        createdAt: createdAt,
        documentUrl: documentUrl,
        currentSymptoms: currentSymptoms,
      );
}

class Hospital {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distance; // in km
  final bool hasICU;
  final bool hasOxygen;
  final int availableBeds;
  final String phone;
  final double rating;

  Hospital({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.hasICU,
    required this.hasOxygen,
    required this.availableBeds,
    required this.phone,
    required this.rating,
  });
}

class AdmissionRecord {
  final String id;
  final String reportId;
  final String patientId;
  final String patientName;
  final String hospitalName;
  final String status;
  final DateTime? admitDate;
  final DateTime? dischargeDate;

  AdmissionRecord({
    required this.id,
    required this.reportId,
    required this.patientId,
    required this.patientName,
    required this.hospitalName,
    required this.status,
    this.admitDate,
    this.dischargeDate,
  });
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
