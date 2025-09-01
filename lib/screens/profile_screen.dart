import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profile_provider.dart';
import '../models/user_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _genderCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = context.read<ProfileProvider>().profile;
    if (p != null) {
      _nameCtrl.text = p.displayName;
      _genderCtrl.text = p.gender ?? '';
      _dobCtrl.text = (p.otherDetails?['dob'] ?? '').toString();
      _heightCtrl.text = (p.otherDetails?['height_cm'] ?? '').toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProfileProvider>();
    final p = pp.profile;
    if (p == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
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
                    decoration: const InputDecoration(labelText: 'Display Name'),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Display Name required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    readOnly: true,
                    initialValue: p.email,
                    decoration: const InputDecoration(labelText: 'Email (read-only)'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _genderCtrl.text.isEmpty ? null : _genderCtrl.text,
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (v) => _genderCtrl.text = v ?? '',
                    decoration: const InputDecoration(labelText: 'Gender'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _dobCtrl,
                    decoration: const InputDecoration(labelText: 'DOB (ISO e.g., 2000-01-01)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _heightCtrl,
                    decoration: const InputDecoration(labelText: 'Height (cm)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: pp.saving ? const CircularProgressIndicator() : const Icon(Icons.save),
                      label: const Text('Save'),
                      onPressed: pp.saving ? null : () async {
                        if (!_formKey.currentState!.validate()) return;
                        final updated = p.copyWith(
                          displayName: _nameCtrl.text.trim(),
                          gender: _genderCtrl.text.isEmpty ? null : _genderCtrl.text,
                          otherDetails: {
                            if (_dobCtrl.text.isNotEmpty) 'dob': _dobCtrl.text,
                            if (_heightCtrl.text.isNotEmpty) 'height_cm': _heightCtrl.text,
                          },
                        );
                        await pp.createOrUpdate(updated);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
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
