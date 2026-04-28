import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class AppState extends ChangeNotifier {
  UserModel? _currentUser;

  final List<EmergencyReport> _reports = [];
  final List<AdmissionRecord> _admissions = [];
  final List<UserModel> _users = [];

  // =====================================================
  // REAL-TIME PATIENT STATUS VARIABLES
  // =====================================================

  String hospitalName = "";
  String emergencyType = "";
  String description = "";
  String appointmentTime = "";
  String admissionStatus = "Pending";

  // =====================================================
  // GETTERS
  // =====================================================

  UserModel? get currentUser => _currentUser;

  List<EmergencyReport> get reports => _reports;

  List<AdmissionRecord> get admissions => _admissions;

  List<UserModel> get users => _users;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.role == "admin";

  // =====================================================
  // DEMO USERS
  // =====================================================

  final List<Map<String, dynamic>> _registeredUsers = [
    {
      "id": "admin_001",
      "fullName": "Admin User",
      "age": 35,
      "gender": "Male",
      "mobileNumber": "9876543210",
      "address": "Hospital HQ, Mumbai",
      "emergencyContact": "9876543211",
      "bloodGroup": "O+",
      "email": "admin@hospital.com",
      "password": "admin123",
      "role": "admin",
    },
    {
      "id": "patient_001",
      "fullName": "Rahul Sharma",
      "age": 28,
      "gender": "Male",
      "mobileNumber": "9123456789",
      "address": "Andheri West, Mumbai",
      "emergencyContact": "9123456780",
      "bloodGroup": "B+",
      "email": "rahul@email.com",
      "password": "rahul123",
      "role": "patient",
    },
  ];

  // =====================================================
  // CONSTRUCTOR
  // =====================================================

  AppState() {
    _seedDemoUsers();
  }

  void _seedDemoUsers() {
    _users.addAll(
      _registeredUsers.map(
        (user) => UserModel.fromMap(user),
      ),
    );
  }

  // =====================================================
  // LOGIN
  // =====================================================

  bool login(String email, String password) {
    try {
      final matchedUser = _registeredUsers.firstWhere(
        (user) => user["email"] == email && user["password"] == password,
      );

      _currentUser = UserModel.fromMap(matchedUser);

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // =====================================================
  // REGISTER
  // =====================================================

  bool register(Map<String, dynamic> newUser) {
    final alreadyExists = _registeredUsers.any(
      (user) => user["email"] == newUser["email"],
    );

    if (alreadyExists) {
      return false;
    }

    final userData = {
      ...newUser,
      "id": "patient_${DateTime.now().millisecondsSinceEpoch}",
      "role": "patient",
    };

    _registeredUsers.add(userData);

    final createdUser = UserModel.fromMap(userData);

    _users.add(createdUser);
    _currentUser = createdUser;

    notifyListeners();
    return true;
  }

  // =====================================================
  // STEP 1:
  // SUBMIT EMERGENCY REPORT
  // =====================================================

  Timer? _statusTimer;

  void submitEmergencyReport({
    required String emergency,
    required String desc,
    required String location,
    required double lat,
    required double lng,
  }) async {
    if (_currentUser == null) return;

    final newReq = {
      'patientId': _currentUser!.id,
      'patientName': _currentUser!.fullName,
      'emergencyType': emergency,
      'condition': desc,
      'location': location,
      'latitude': lat,
      'longitude': lng,
      'status': 'pending',
      'timestamp': DateTime.now().toIso8601String(),
      'age': _currentUser!.age,
      'gender': _currentUser!.gender,
      'bloodGroup': _currentUser!.bloodGroup,
      'previousReportUrl': 'https://example.com/reports/${_currentUser!.id}.pdf',
      'etaMinutes': 10,
      'severity': 'HIGH', // Default for demo
    };

    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/emergencies'),
        body: json.encode(newReq),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        final created = json.decode(response.body);
        final reportId = created['id'];

        final report = EmergencyReport(
          id: reportId,
          patientId: _currentUser!.id,
          patientName: _currentUser!.fullName,
          emergencyType: emergency,
          description: desc,
          location: location,
          latitude: lat,
          longitude: lng,
          status: "pending",
          createdAt: DateTime.now(),
          currentSymptoms: [emergency],
        );

        _reports.insert(0, report);

        // Reset status page initially
        hospitalName = "";
        emergencyType = emergency;
        description = desc;
        appointmentTime = "Awaiting hospital review...";
        admissionStatus = "Pending";

        notifyListeners();
        
        _startStatusPolling(reportId);
      }
    } catch (e) {
      debugPrint("Submit error: $e");
    }
  }

  void _startStatusPolling(String reportId) {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        final response = await http.get(Uri.parse('http://localhost:3000/emergencies'));
        if (response.statusCode == 200) {
          final List data = json.decode(response.body);
          final current = data.firstWhere((e) => e['id'] == reportId, orElse: () => null);
          if (current != null && current['status'] != admissionStatus.toLowerCase()) {
             _handleStatusChange(current['status']);
          }
        }
      } catch (e) {
        debugPrint("Status polling error: $e");
      }
    });
  }

  void _listenToReportStatus(String reportId) {
    // Local mock mode - sync handled by polling
  }

  void _handleStatusChange(String status) {
    if (status == "accepted") {
      admissionStatus = "Admission Accepted";
      appointmentTime = "Hospital has accepted your request.";
    } else if (status == "rejected") {
      admissionStatus = "Admission Rejected";
      appointmentTime = "Request was rejected by the hospital.";
    } else if (status == "admitted") {
      admissionStatus = "Admitted";
      appointmentTime = "You have been admitted to the hospital.";
    } else if (status == "discharged") {
      admissionStatus = "Discharged";
      appointmentTime = "Patient discharged successfully.";
    }
    notifyListeners();
  }

  // =====================================================
  // STEP 2:
  // USER CLICKS APPOINTMENT IN HOSPITAL PAGE
  // =====================================================

  void bookHospitalAppointment({
    required String hospital,
    required String emergency,
    required String desc,
  }) {
    hospitalName = hospital;
    emergencyType = emergency;
    description = desc;
    appointmentTime = "Waiting for hospital approval";
    admissionStatus = "Pending";

    notifyListeners();
  }

  // =====================================================
  // NEW METHOD
  // FIX FOR ADMIN PANEL ERROR
  // =====================================================

  void updateAdmissionStatus({
    required String hospital,
    required String emergency,
    required String desc,
    required String time,
    required String status,
  }) {
    hospitalName = hospital;
    emergencyType = emergency;
    description = desc;
    appointmentTime = time;
    admissionStatus = status;

    notifyListeners();
  }

  // =====================================================
  // STEP 3:
  // ADMIN ACCEPT / REJECT / ADMIT
  // =====================================================

  void updateReportStatus(
    String reportId,
    String newStatus,
  ) {
    // Update local memory
    final reportIndex = _reports.indexWhere(
      (report) => report.id == reportId,
    );

    if (reportIndex == -1) return;
    
    final oldReport = _reports[reportIndex];
    _reports[reportIndex] = oldReport.copyWith(
      status: newStatus,
    );

    if (reportIndex != -1) {
      final oldReport = _reports[reportIndex];
      _reports[reportIndex] = oldReport.copyWith(
        status: newStatus,
      );
    }

    // Real-time patient status update
    if (newStatus == "accepted") {
      admissionStatus = "Admission Accepted";
      appointmentTime = "Hospital approved your request";
    }

    if (newStatus == "rejected") {
      admissionStatus = "Admission Rejected";
      appointmentTime = "Rejected by hospital";
    }

    if (newStatus == "admitted") {
      admissionStatus = "Admitted";
      appointmentTime = "Immediate Admission";

      _admissions.add(
        AdmissionRecord(
          id: "adm_${DateTime.now().millisecondsSinceEpoch}",
          reportId: oldReport.id,
          patientId: oldReport.patientId,
          patientName: oldReport.patientName,
          hospitalName:
              hospitalName.isEmpty ? "City General Hospital" : hospitalName,
          status: "admitted",
          admitDate: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }

  // =====================================================
  // STEP 4:
  // ADMIN DISCHARGE
  // =====================================================

  void dischargePatient(String admissionId) {
    final admissionIndex = _admissions.indexWhere(
      (admission) => admission.id == admissionId,
    );

    if (admissionIndex == -1) return;

    final oldAdmission = _admissions[admissionIndex];

    _admissions[admissionIndex] = AdmissionRecord(
      id: oldAdmission.id,
      reportId: oldAdmission.reportId,
      patientId: oldAdmission.patientId,
      patientName: oldAdmission.patientName,
      hospitalName: oldAdmission.hospitalName,
      status: "discharged",
      admitDate: oldAdmission.admitDate,
      dischargeDate: DateTime.now(),
    );

    admissionStatus = "Discharged";
    appointmentTime = "Patient discharged successfully";

    notifyListeners();
  }

  // =====================================================
  // FILTERED DATA
  // =====================================================

  List<EmergencyReport> get myReports {
    if (_currentUser == null) return [];

    return _reports
        .where(
          (report) => report.patientId == _currentUser!.id,
        )
        .toList();
  }

  List<AdmissionRecord> get myAdmissions {
    if (_currentUser == null) return [];

    return _admissions
        .where(
          (admission) => admission.patientId == _currentUser!.id,
        )
        .toList();
  }

  Future<void> syncMedicalReport({
    required String name,
    required Uint8List bytes,
    required String date,
  }) async {
    if (_currentUser == null) return;

    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/reports'),
        body: json.encode({
          'patientId': _currentUser!.id,
          'patientName': _currentUser!.fullName,
          'reportName': name,
          'date': date,
          'fileContent': base64Encode(bytes),
        }),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 201) {
        debugPrint("Report synced successfully");
      }
    } catch (e) {
      debugPrint("Sync report error: $e");
    }
  }
}
