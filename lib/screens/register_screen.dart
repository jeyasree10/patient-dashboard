// lib/screens/register_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../services/theme.dart';
import 'patient_dashboard.dart';


class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emergencyCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String _gender = 'Male';
  String _bloodGroup = 'O+';
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    for (var c in [_nameCtrl, _ageCtrl, _mobileCtrl, _addressCtrl, _emergencyCtrl, _emailCtrl, _passCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 500));

    final data = {
      'fullName': _nameCtrl.text.trim(),
      'age': int.tryParse(_ageCtrl.text.trim()) ?? 0,
      'gender': _gender,
      'mobileNumber': _mobileCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'emergencyContact': _emergencyCtrl.text.trim(),
      'bloodGroup': _bloodGroup,
      'email': _emailCtrl.text.trim(),
      'password': _passCtrl.text.trim(),
    };

    final success = context.read<AppState>().register(data);
    setState(() => _loading = false);

    if (mounted) {
      if (success) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const PatientDashboard()),
          (_) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email already registered!'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildCard('Personal Information', Icons.person, [
                _field(_nameCtrl, 'Full Name', Icons.person_outline,
                    validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                _field(_ageCtrl, 'Age', Icons.cake, keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: const InputDecoration(labelText: 'Gender', prefixIcon: Icon(Icons.people)),
                  items: genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (v) => setState(() => _gender = v!),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _bloodGroup,
                  decoration: const InputDecoration(labelText: 'Blood Group', prefixIcon: Icon(Icons.bloodtype)),
                  items: bloodGroups.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                  onChanged: (v) => setState(() => _bloodGroup = v!),
                ),
              ]),
              const SizedBox(height: 16),
              _buildCard('Contact Information', Icons.contact_phone, [
                _field(_mobileCtrl, 'Mobile Number', Icons.phone, keyboardType: TextInputType.phone,
                    validator: (v) => v!.length < 10 ? 'Enter valid number' : null),
                const SizedBox(height: 14),
                _field(_addressCtrl, 'Address', Icons.location_on, maxLines: 2,
                    validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                _field(_emergencyCtrl, 'Emergency Contact', Icons.emergency, keyboardType: TextInputType.phone,
                    validator: (v) => v!.isEmpty ? 'Required' : null),
              ]),
              const SizedBox(height: 16),
              _buildCard('Account', Icons.lock, [
                _field(_emailCtrl, 'Email', Icons.email, keyboardType: TextInputType.emailAddress,
                    validator: (v) => !v!.contains('@') ? 'Enter valid email' : null),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => v!.length < 6 ? 'Min 6 characters' : null,
                ),
              ]),
              const SizedBox(height: 24),
              _loading
                  ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed))
                  : ElevatedButton.icon(
                      onPressed: _register,
                      icon: const Icon(Icons.how_to_reg),
                      label: const Text('Register', style: TextStyle(fontSize: 16)),
                    ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String title, IconData icon, List<Widget> children) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(icon, color: AppTheme.primaryRed),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ]),
              const Divider(height: 20),
              ...children,
            ],
          ),
        ),
      );

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: ctrl,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        validator: validator,
      );
}
