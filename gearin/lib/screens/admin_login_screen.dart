import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/admin_auth_provider.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pinController = TextEditingController();
  final _confirmationController = TextEditingController();
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AdminAuthProvider>();
    final isSetup = !auth.hasPin;

    return Scaffold(
      appBar: AppBar(title: Text(isSetup ? 'Atur akses admin' : 'Login admin')),
      body: !auth.isInitialized
          ? const Center(child: CircularProgressIndicator())
          : auth.errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(auth.errorMessage!, textAlign: TextAlign.center),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 56,
                    color: Color(0xFF35452B),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isSetup ? 'Buat PIN admin' : 'Masuk sebagai admin',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isSetup
                        ? 'Buat PIN 6 angka untuk mengelola alat dan peminjaman. Atur PIN sebelum perangkat digunakan orang lain.'
                        : 'Masukkan PIN admin untuk membuka fitur pengelolaan.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'PIN admin (6 angka)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.length != 6
                        ? 'Masukkan PIN yang terdiri dari 6 angka.'
                        : null,
                  ),
                  if (isSetup) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmationController,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Ulangi PIN admin',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value != _pinController.text
                          ? 'PIN belum sama.'
                          : null,
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Color(0xFFB05B3C)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isSubmitting ? null : _submit,
                    child: Text(
                      _isSubmitting
                          ? 'Memproses...'
                          : isSetup
                          ? 'Simpan PIN'
                          : 'Masuk',
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final auth = context.read<AdminAuthProvider>();
      if (auth.hasPin) {
        final success = await auth.login(_pinController.text);
        if (!success) {
          setState(() => _errorMessage = 'PIN admin tidak sesuai.');
          return;
        }
      } else {
        await auth.setupPin(_pinController.text);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
