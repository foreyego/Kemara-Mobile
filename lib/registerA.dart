import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterStepA extends StatefulWidget {
  final Function(Map<String, dynamic>) onSaved;

  const RegisterStepA({super.key, required this.onSaved});

  @override
  State<RegisterStepA> createState() => RegisterStepAState();
}

class RegisterStepAState extends State<RegisterStepA> {
  final formKey = GlobalKey<FormState>();

  // Controller untuk ambil nilai input
  final namaController = TextEditingController();
  final nisnController = TextEditingController();
  final npsnController = TextEditingController();
  final nikController = TextEditingController();
  final tempatLahirController = TextEditingController();
  final alamatController = TextEditingController();
  final rtController = TextEditingController();
  final rwController = TextEditingController();
  final kelurahanController = TextEditingController();
  final kecamatanController = TextEditingController();

  String? errorMessage;
  String? gender = "Laki-laki";
  String? agama = "Islam";
  DateTime? tglLahir;
  final TextEditingController tglLahirController = TextEditingController();

  final List<String> agamaList = [
    "Islam",
    "Kristen",
    "Katolik",
    "Hindu",
    "Buddha",
    "Konghucu"
  ];

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2010, 1, 1),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        tglLahir = picked;
        tglLahirController.text =
            "${picked.year}-${picked.month.toString().padLeft(2,'0')}-${picked.day.toString().padLeft(2,'0')}";
      });
    }
  }

  /// 🔹 Fungsi untuk validasi ke server PHP
  Future<bool> validateData() async {
    // 🔍 Hitung umur di sisi Flutter (client-side)
    if (tglLahir != null) {
      final now = DateTime.now();
      int umur = now.year - tglLahir!.year;
      if (now.month < tglLahir!.month ||
          (now.month == tglLahir!.month && now.day < tglLahir!.day)) {
        umur--; // koreksi kalau belum ulang tahun
      }

      if (umur > 21) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Umur maksimal 21 tahun untuk mendaftar")),
        );
        return false; // hentikan proses
      }

      if (umur < 14) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Umur minimal 15 tahun untuk mendaftar")),
        );
        return false; // hentikan proses
      }
    }
    final url = Uri.parse("http://172.20.10.3/API_KemaraMobile/cek_data.php"); // ganti sesuai hosting/server Anda
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nisn": nisnController.text,
          "nama_lengkap": namaController.text,
          "tanggal_lahir": tglLahirController.text,
        }),
      );
    final result = jsonDecode(response.body);      

      if (result["status"] == "success") {
        // simpan data ke parent
        widget.onSaved({
          "nisn": nisnController.text,
          "nama_lengkap": namaController.text,
          "tanggal_lahir": tglLahirController.text,
          "npsn": npsnController.text,
          "nik": nikController.text,
          "tempat_lahir": tempatLahirController.text,
          "jenis_kelamin": gender,
          "agama": agama,
          "alamat": alamatController.text,
          "rt": rtController.text,
          "rw": rwController.text,
          "kelurahan": kelurahanController.text,
          "kecamatan": kecamatanController.text,
        });
        return true;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Data tidak valid")),
        );
        return false;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal terhubung ke server: $e")),
      );
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFfaf3e9),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25, vertical: 16),
            child: Text(
              "A. Data Peserta",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: "Nama Lengkap",
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nisnController,
                      decoration: const InputDecoration(
                        labelText: "NISN",
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: npsnController,
                      decoration: const InputDecoration(
                        labelText: "NPSN",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nikController,
                      decoration: const InputDecoration(
                        labelText: "NIK",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // TEMPAT & TANGGAL LAHIR
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: tempatLahirController,
                            decoration: const InputDecoration(
                              labelText: "Tempat Lahir",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: tglLahirController,
                            readOnly: true,
                            decoration: const InputDecoration(
                              labelText: "Tanggal Lahir",
                              border: OutlineInputBorder(),
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            onTap: _pickDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: gender,
                      decoration: const InputDecoration(
                        labelText: "Jenis Kelamin",
                        border: OutlineInputBorder(),
                      ),
                      items: ["Laki-laki", "Perempuan"]
                          .map((g) =>
                              DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (val) => setState(() => gender = val),
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      value: agama,
                      decoration: const InputDecoration(
                        labelText: "Agama",
                        border: OutlineInputBorder(),
                      ),
                      items: agamaList
                          .map((a) =>
                              DropdownMenuItem(value: a, child: Text(a)))
                          .toList(),
                      onChanged: (val) => setState(() => agama = val),
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: alamatController,
                      decoration: const InputDecoration(
                        labelText: "Alamat",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: rtController,
                            decoration: const InputDecoration(
                              labelText: "RT",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: rwController,
                            decoration: const InputDecoration(
                              labelText: "RW",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: kelurahanController,
                            decoration: const InputDecoration(
                              labelText: "Kelurahan",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: kecamatanController,
                            decoration: const InputDecoration(
                              labelText: "Kecamatan",
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
