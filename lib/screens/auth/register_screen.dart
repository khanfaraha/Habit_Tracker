import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_profile.dart';
import '../home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _gender;
  DateTime? _dob;
  final _heightCtrl = TextEditingController();
  bool _agreed = false;
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Display Name *', prefixIcon: Icon(Icons.person)),
                    validator: (v) => Validators.required(v, field: 'Display Name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email *', prefixIcon: Icon(Icons.email)),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password *',
                      prefixIcon: const Icon(Icons.lock),
                      helperText: 'Min 8 chars, include upper, lower, number',
                      suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: Validators.password,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Gender'),
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    value: _gender,
                    onChanged: (v) => setState(() => _gender = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _heightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Height (cm)', prefixIcon: Icon(Icons.height)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InputDatePickerFormField(
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                          initialDate: DateTime(2000,1,1),
                          fieldLabelText: 'DOB',
                          onDateSaved: (d) => _dob = d,
                          onDateSubmitted: (d) => _dob = d,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Checkbox(
                        value: _agreed,
                        onChanged: (v) => setState(() => _agreed = v ?? false),
                      ),
                      const Expanded(child: Text('I agree to the Terms & Conditions')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.person_add),
                      label: auth.loading ? const CircularProgressIndicator() : const Text('Register'),
                      onPressed: auth.loading ? null : () async {
                        if (!_agreed) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please agree to Terms & Conditions')));
                          return;
                        }
                        if (!_formKey.currentState!.validate()) return;
                        _formKey.currentState!.save();
                        await auth.register(email: _emailCtrl.text.trim(), password: _passCtrl.text, displayName: _nameCtrl.text.trim());
                        if (mounted && auth.user != null) {
                          // Save profile to Firestore
                          final fs = FirestoreService();
                          final profile = UserProfile(
                            displayName: _nameCtrl.text.trim(),
                            email: _emailCtrl.text.trim(),
                            gender: _gender,
                            otherDetails: {
                              if (_dob != null) 'dob': _dob!.toIso8601String(),
                              if (_heightCtrl.text.isNotEmpty) 'height_cm': _heightCtrl.text,
                            },
                            darkMode: false,
                          );
                          await fs.setUser(auth.user!.uid, profile.toMap());
                          if (mounted) {
                            Navigator.pushReplacementNamed(context, HomeScreen.routeName);
                          }
                        } else if (auth.error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(auth.error!)));
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
