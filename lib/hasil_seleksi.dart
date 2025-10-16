import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HasilSeleksiPage extends StatefulWidget {
  const HasilSeleksiPage({super.key});

  @override
  State<HasilSeleksiPage> createState() => _HasilSeleksiPageState();
}

class _HasilSeleksiPageState extends State<HasilSeleksiPage> {
  List<dynamic> hasilSeleksi = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHasilSeleksi();
  }

  Future<void> fetchHasilSeleksi() async {
    try {
      final response = await http.get(
        Uri.parse("http://172.20.10.3/API_KemaraMobile/get_hasilseleksi.php"), 
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);

        if (jsonData["status"] == "success") {
          setState(() {
            hasilSeleksi = jsonData["data"];
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(jsonData["message"])),
          );
        }
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal memuat data")),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget _buildSeleksiContent() {
    return Scaffold(
      appBar: AppBar(
      title: const Text(
        "Hasil Seleksi",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF0D3B66), // biru tua
        ),
      ),
      backgroundColor: Color(0xFFfaf3e9),
      automaticallyImplyLeading: false,
    ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasilSeleksi.isEmpty
              ? const Center(child: Text("Belum ada data seleksi"))
              : Container(
                color: Color(0xFFfaf3e9),
              child : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: hasilSeleksi.length,
                  itemBuilder: (context, index) {
                    final item = hasilSeleksi[index];
                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Color(0xFF0D3B66),
                          child: Text(
                            "${index + 1}", // ranking
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        title: Text(
                          item["nama_lengkap"],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          "${item["no_peserta"]}\n"
                          "Umur: ${item["umur"]} tahun",
                        ),
                        trailing: Text(
                          "${item["nilai"]}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF0D3B66),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildSeleksiContent(),
    );
  }
}
