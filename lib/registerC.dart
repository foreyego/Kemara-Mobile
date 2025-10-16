import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterStepC extends StatefulWidget {
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic> formData;


  const RegisterStepC({super.key, required this.onSaved, required this.formData,});

  @override
  State<RegisterStepC> createState() => RegisterStepCState();
}

class RegisterStepCState extends State<RegisterStepC> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController telpController = TextEditingController();

  bool isLoading = false;

  Future<void> submitData() async {
    if (!_formKey.currentState!.validate()) return;

    final nisn = widget.formData['nisn'];
    if (nisn == null || nisn.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NISN tidak tersedia')),
      );
      return;
    }

    setState(() => isLoading = true);

    final email = emailController.text.trim();
    final noTelp = telpController.text.trim();

    try {
      final response = await http.post(
        Uri.parse('http://172.20.10.3/API_KemaraMobile/akun_siswa.php'),
        body: {
          'nisn': nisn,
          'email': email,
          'no_telp': noTelp,
        },
      );

      print("RESPONSE BODY: ${response.body}");

      final data = jsonDecode(response.body);
      if (data is! Map<String, dynamic>) {
        throw Exception("Response bukan JSON valid");
      }

      if (response.statusCode == 200 && data['status'] == 'success') {
        widget.onSaved({
          'email': email,
          'no_telp': noTelp,
          'no_peserta': data['no_peserta'],
        });
        if (mounted) Navigator.pushReplacementNamed(context, '/register_notification');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Gagal menyimpan data')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "C. Kontak Peserta",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D3B66),
                ),
              ),
              const SizedBox(height: 16),

              // Field Email
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Email wajib diisi';
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Format email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Field No Telp
              TextFormField(
                controller: telpController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'No. Telepon',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'No. Telp wajib diisi';
                  if (!RegExp(r'^\d+$').hasMatch(value)) {
                    return 'Hanya angka yang diperbolehkan';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

            ],
          ),
        ),
      ),
    );
  }
}
