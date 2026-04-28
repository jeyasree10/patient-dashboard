// lib/screens/admission_status_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/app_state.dart';
import '../services/theme.dart';

class AdmissionStatusScreen extends StatelessWidget {
  const AdmissionStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // =========================================
          // PAGE TITLE
          // =========================================

          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Admission Status",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // =========================================
          // STATUS CARD
          // =========================================

          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.local_hospital,
                        color: AppTheme.primaryRed,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          "Hospital Appointment Details",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),

                  // =========================================
                  // HOSPITAL DETAILS
                  // =========================================

                  _statusTile(
                    icon: Icons.local_hospital,
                    title: "Hospital Name",
                    value: state.hospitalName.isEmpty
                        ? "No hospital selected"
                        : state.hospitalName,
                  ),

                  _statusTile(
                    icon: Icons.emergency,
                    title: "Emergency Type",
                    value: state.emergencyType.isEmpty
                        ? "Not provided"
                        : state.emergencyType,
                  ),

                  _statusTile(
                    icon: Icons.description,
                    title: "Description",
                    value: state.description.isEmpty
                        ? "No description available"
                        : state.description,
                  ),

                  _statusTile(
                    icon: Icons.access_time,
                    title: "Appointment Time",
                    value: state.appointmentTime.isEmpty
                        ? "Not scheduled yet"
                        : state.appointmentTime,
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),

                  // =========================================
                  // FINAL STATUS BOX
                  // =========================================

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _statusColor(
                        state.admissionStatus,
                      ).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _statusColor(
                          state.admissionStatus,
                        ),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Current Admission Status",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.admissionStatus.isEmpty
                              ? "Pending"
                              : state.admissionStatus,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: _statusColor(
                              state.admissionStatus,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // =========================================
                  // STATUS MESSAGE
                  // =========================================

                  Text(
                    _statusMessage(state.admissionStatus),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // REUSABLE STATUS TILE
  // =========================================

  Widget _statusTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22,
            color: AppTheme.primaryRed,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================
  // STATUS COLOR LOGIC
  // =========================================

  Color _statusColor(String status) {
    final value = status.toLowerCase();

    if (value.contains("accepted")) {
      return Colors.green;
    }

    if (value.contains("rejected")) {
      return Colors.red;
    }

    if (value.contains("admitted")) {
      return Colors.blue;
    }

    if (value.contains("discharged")) {
      return Colors.orange;
    }

    return Colors.grey;
  }

  // =========================================
  // STATUS MESSAGE
  // =========================================

  String _statusMessage(String status) {
    final value = status.toLowerCase();

    if (value.contains("accepted")) {
      return "Your hospital admission request has been accepted.";
    }

    if (value.contains("rejected")) {
      return "Your hospital admission request has been rejected.";
    }

    if (value.contains("admitted")) {
      return "You have been admitted successfully.";
    }

    if (value.contains("discharged")) {
      return "You have been discharged from the hospital.";
    }

    return "Your request is waiting for hospital/admin approval.";
  }
}
