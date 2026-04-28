// lib/screens/profile_screen.dart

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

import '../services/app_state.dart';
import '../services/theme.dart';

class MedicalReport {
  final String name;
  final Uint8List bytes;
  final String date;

  MedicalReport({
    required this.name,
    required this.bytes,
    required this.date,
  });
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Patient Details
  final TextEditingController _ageCtrl = TextEditingController();
  final TextEditingController _genderCtrl = TextEditingController();

  // Medical Details
  final TextEditingController _bpCtrl = TextEditingController();
  final TextEditingController _sugarCtrl = TextEditingController();
  final TextEditingController _cholesterolCtrl = TextEditingController();
  final TextEditingController _bloodGroupCtrl = TextEditingController();
  final TextEditingController _allergyCtrl = TextEditingController();
  final TextEditingController _medicineCtrl = TextEditingController();

  // Extra Medical Fields
  final TextEditingController _heightCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _heartRateCtrl = TextEditingController();
  final TextEditingController _oxygenCtrl = TextEditingController();
  final TextEditingController _temperatureCtrl = TextEditingController();
  final TextEditingController _emergencyContactCtrl = TextEditingController();

  List<MedicalReport> medicalReports = [];

  @override
  void dispose() {
    _ageCtrl.dispose();
    _genderCtrl.dispose();

    _bpCtrl.dispose();
    _sugarCtrl.dispose();
    _cholesterolCtrl.dispose();
    _bloodGroupCtrl.dispose();
    _allergyCtrl.dispose();
    _medicineCtrl.dispose();

    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _heartRateCtrl.dispose();
    _oxygenCtrl.dispose();
    _temperatureCtrl.dispose();
    _emergencyContactCtrl.dispose();

    super.dispose();
  }

  // ======================================================
  // SAVE MEDICAL REPORT AS PDF
  // ======================================================

  Future<void> saveMedicalRecordAsPDF() async {
    final state = context.read<AppState>();
    final user = state.currentUser!;

    final pdf = pw.Document();

    final now = DateTime.now();
    final formattedDate = DateFormat('dd MMM yyyy - hh:mm a').format(now);

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  "Medical Report",
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 20),

                pw.Text("Generated On: $formattedDate"),

                pw.SizedBox(height: 10),
                pw.Divider(),
                pw.SizedBox(height: 10),

                // PERSONAL DETAILS
                pw.Text(
                  "Patient Personal Details",
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                pw.Text("Name: ${user.fullName}"),
                pw.Text("Email: ${user.email}"),
                pw.Text(
                  "Contact Number: ${user.mobileNumber}",
                ),
                pw.Text("Age: ${_ageCtrl.text}"),
                pw.Text("Gender: ${_genderCtrl.text}"),

                pw.SizedBox(height: 20),
                pw.Divider(),
                pw.SizedBox(height: 10),

                // MEDICAL DETAILS
                pw.Text(
                  "Medical Details",
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                pw.Text("Blood Pressure: ${_bpCtrl.text}"),
                pw.Text("Sugar Level: ${_sugarCtrl.text}"),
                pw.Text("Cholesterol: ${_cholesterolCtrl.text}"),
                pw.Text("Blood Group: ${_bloodGroupCtrl.text}"),
                pw.Text("Allergies: ${_allergyCtrl.text}"),
                pw.Text(
                  "Current Medicines: ${_medicineCtrl.text}",
                ),
                pw.Text("Height: ${_heightCtrl.text}"),
                pw.Text("Weight: ${_weightCtrl.text}"),
                pw.Text("Heart Rate: ${_heartRateCtrl.text}"),
                pw.Text("Oxygen Level: ${_oxygenCtrl.text}"),
                pw.Text(
                  "Body Temperature: ${_temperatureCtrl.text}",
                ),
                pw.Text(
                  "Emergency Contact: ${_emergencyContactCtrl.text}",
                ),

                pw.SizedBox(height: 30),
                pw.Divider(),

                pw.Text(
                  "Generated by MedEmergency System",
                ),
              ],
            ),
          );
        },
      ),
    );

    final pdfBytes = await pdf.save();

    final report = MedicalReport(
      name: "Medical Report ${medicalReports.length + 1}",
      bytes: pdfBytes,
      date: formattedDate,
    );
    
    setState(() {
      medicalReports.insert(0, report);
    });

    // Sync with Staff Dashboard
    await state.syncMedicalReport(
      name: report.name,
      bytes: report.bytes,
      date: report.date,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Medical PDF Saved Successfully",
        ),
      ),
    );

    // OPEN PDF
    await Printing.layoutPdf(
      onLayout: (format) async => pdfBytes,
    );
  }

  // ======================================================
  // UI
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user = state.currentUser!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ======================================================
          // PROFILE HEADER
          // ======================================================

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryRed,
                    child: Text(
                      user.fullName.isNotEmpty
                          ? user.fullName[0].toUpperCase()
                          : "U",
                      style: const TextStyle(
                        fontSize: 36,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                  Text(
                    user.mobileNumber,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ======================================================
          // MEDICAL RECORD FORM
          // ======================================================

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Medical Record",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _field(_ageCtrl, "Age"),
                  _field(_genderCtrl, "Gender"),
                  _field(
                    _bpCtrl,
                    "Blood Pressure (BP)",
                  ),
                  _field(
                    _sugarCtrl,
                    "Sugar Level",
                  ),
                  _field(
                    _cholesterolCtrl,
                    "Cholesterol",
                  ),
                  _field(
                    _bloodGroupCtrl,
                    "Blood Group",
                  ),
                  _field(
                    _allergyCtrl,
                    "Allergies",
                  ),
                  _field(
                    _medicineCtrl,
                    "Current Medicines",
                  ),
                  _field(_heightCtrl, "Height"),
                  _field(_weightCtrl, "Weight"),
                  _field(
                    _heartRateCtrl,
                    "Heart Rate",
                  ),
                  _field(
                    _oxygenCtrl,
                    "Oxygen Level",
                  ),
                  _field(
                    _temperatureCtrl,
                    "Body Temperature",
                  ),
                  _field(
                    _emergencyContactCtrl,
                    "Emergency Contact Number",
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saveMedicalRecordAsPDF,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryRed,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                      ),
                      child: const Text(
                        "Save Medical Record",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ======================================================
          // MEDICAL REPORTS SECTION
          // ======================================================

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.picture_as_pdf,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Medical Reports",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "${medicalReports.length} PDFs",
                      ),
                    ],
                  ),
                  const Divider(),
                  if (medicalReports.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        "No PDF reports yet",
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: medicalReports.length,
                      itemBuilder: (context, index) {
                        final report = medicalReports[index];

                        return ListTile(
                          leading: const Icon(
                            Icons.picture_as_pdf,
                            color: Colors.red,
                          ),
                          title: Text(report.name),
                          subtitle: Text(report.date),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.visibility,
                            ),
                            onPressed: () async {
                              await Printing.layoutPdf(
                                onLayout: (format) async => report.bytes,
                              );
                            },
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // REUSABLE FIELD
  // ======================================================

  Widget _field(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
