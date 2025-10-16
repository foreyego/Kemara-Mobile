import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:convert';
import 'registerC.dart';

class RegisterStepB extends StatefulWidget {
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic> formData;

  const RegisterStepB({
    super.key,
    required this.onSaved,
    required this.formData,
  });

  @override
  State<RegisterStepB> createState() => RegisterStepBState();
}

class RegisterStepBState extends State<RegisterStepB> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();


  Map<String, File?> uploadedDocs = {
    "Ijazah/SKL": null,
    "Kartu Keluarga": null,
    "Akta Kelahiran": null,
    "Rapor Semester 1": null,
    "Rapor Semester 2": null,
    "Rapor Semester 3": null,
    "Rapor Semester 4": null,
    "Rapor Semester 5": null,
  };

  Future<File> convertToJpg(File file) async {
    final targetPath = file.path.replaceAll(".heic", ".jpg");

    final XFile? result = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      format: CompressFormat.jpeg,
    );

    // kalau berhasil compress → kembalikan File baru
    if (result != null) {
      return File(result.path);
    }

    // fallback kalau gagal → balikin file asli
    return file;
  }

  Future<void> _pickFile(String docType) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      File file = File(picked.path); // pastikan diubah jadi File

      // konversi HEIC ke JPG
      if (file.path.toLowerCase().endsWith(".heic")) {
        file = await convertToJpg(file);
      }

      setState(() {
        uploadedDocs[docType] = file;
      });

      final success = await _uploadToServer(docType, file);
      if (success != null) {
        widget.onSaved({docType: success});
      }
    }
  }

  Future<String?> _uploadToServer(String jenisBerkas, File file) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse("http://172.20.10.3/API_KemaraMobile/unggah_dokumen.php"),
      );

      // 🔹 Ambil NISN dari Step A
      final nisn = widget.formData["nisn"] ?? "";
      request.fields['nisn'] = nisn;
      request.fields['jenis_berkas'] = jenisBerkas;

      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print("==== RAW RESPONSE START ====");
      print(responseBody);
      print("==== RAW RESPONSE END ====");
      final result = jsonDecode(responseBody);

      if (result["status"] == "success") {
        widget.onSaved({jenisBerkas: result["path"]}); // 🔹 simpan ke formData
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("$jenisBerkas berhasil diunggah")),
        );
        return result["path"];
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result["message"] ?? "Upload gagal")),
        );
        return null;
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error upload: $e")));
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== TITLE =====
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 16),
            child: const Text(
              "B. Unggah Dokumen",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D3B66),
              ),
            ),
          ),

          // ===== FORM =====
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
              child: Form(
                key: _formKey,
                child: Column(
                  children:
                      uploadedDocs.keys
                          .map((doc) => _buildUploadField(doc))
                          .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // === METHOD UPLOAD FIELD ===
  Widget _buildUploadField(String label) {
    final file = uploadedDocs[label];

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _pickFile(label),
            child: Container(
              height: 55,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      file != null
                          ? "File dipilih: ${file.path.split('/').last}"
                          : "Pilih File",
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.upload_file, color: Colors.orange),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
