import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dashboard.dart';
import 'login.dart';


class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  int _currentPage = 0;
  int _selectedIndex = 2;

  final List<IconData> _icons = [
    Icons.home,
    Icons.assignment_turned_in,
    Icons.person,
  ];

  final List<String> _labels = [
    "Dashboard",
    "Hasil Seleksi",
    "Profil",
  ];

  Map<String, dynamic>? akunData;
  Map<String, dynamic>? dataSiswa;
  List<dynamic> berkasSiswa = [];
  List<dynamic> nilaiSiswa = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final nisn = prefs.getString("nisn"); // identitas unik siswa
    print ("NISN= $nisn");

    if (nisn == null) {
      // Kalau belum login, set loading = false
      setState(() {
        loading = false;
        akunData = null; // tandai tidak ada data
      });
      return;
    }

    try {
      // Fetch akun
      var akunRes = await http.post(
        Uri.parse("http://172.20.10.3/API_KemaraMobile/get_akunsiswa.php"),
        body: {"nisn": nisn},
      );
      print("Akun response: ${akunRes.body}");
      akunData = jsonDecode(akunRes.body)["data"];

      // Fetch data siswa
      var dataRes = await http.post(
        Uri.parse("http://172.20.10.3/API_KemaraMobile/get_datasiswa.php"),
        body: {"nisn": nisn},
      );
      print("Data response: ${dataRes.body}");
      dataSiswa = jsonDecode(dataRes.body)["data"];

      // Fetch nilai siswa
      var nilaiRes = await http.post(
        Uri.parse("http://172.20.10.3/API_KemaraMobile/get_nilaisiswa.php"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {"nisn": nisn},
      );
      print("Nilai response: ${nilaiRes.body}");
      nilaiSiswa = jsonDecode(nilaiRes.body)["data"];

    } catch (e) {
      debugPrint("Error load data: $e");
    }

    setState(() => loading = false);
  }

  Widget _buildInfoCard(String label, String? value) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value ?? "-"),
      ),
    );
  }

  
  Widget _buildProfileContent() {
    // kalau belum login (akunData null)
    if (akunData == null) {
      return Scaffold(
        appBar: AppBar(
        title: const Text(
          "Profil",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D3B66), // biru tua
          ),
        ),
        backgroundColor: Color(0xFFfaf3e9),
        automaticallyImplyLeading: false,
      ),
        body: Container(
          color: const Color.fromARGB(255, 230, 222, 210), // background cream
          width: double.infinity,
          child: Center(
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 4,
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 48,
                      color: Color(0xFF0D3B66),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Silakan login terlebih dahulu\nuntuk mengakses halaman ini",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D3B66),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D3B66),
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        // Arahkan ke halaman login (pakai push biasa)
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginPage()),
                        );
                      },
                      child: const Text(
                        "Login Sekarang",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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
    return Scaffold(
      appBar: AppBar(
      title: const Text(
        "Profil Peserta",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF0D3B66), // biru
        ),
      ),
      backgroundColor: const Color(0xFFfaf3e9),
      automaticallyImplyLeading: false,
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: const Color(0xFF0D3B66),
        labelColor: const Color(0xFF0D3B66),       // warna teks tab aktif
        unselectedLabelColor: Colors.black54,      // warna teks tab tidak aktif
        tabs: const [
          Tab(text: "Akun"),
          Tab(text: "Data"),
          Tab(text: "Nilai"),
        ],
      ),
    ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // ====== Tab Akun ======
                Container(
                color: const Color(0xFFfaf3e9),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          _buildInfoCard("No Peserta", akunData?["no_peserta"]),
                          _buildInfoCard("NISN", akunData?["NISN"]),
                          _buildInfoCard("Email", akunData?["email"]),
                          _buildInfoCard("No. Telepon", akunData?["no_telp"]),
                          _buildInfoCard("Status Akun", akunData?["status_akun"]),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16), // kasih jarak samping & bawah
                      child: SizedBox(
                        width: double.infinity, // full width
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 163, 19, 19),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.clear();

                            // pindah ke halaman login (sebaiknya bukan ke dashboard kalau logout)
                            Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
                          },
                          child: const Text(
                            "Logout",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                ),

                // ====== Tab Data ======
                Container(
                color: Color(0xFFfaf3e9),
                child: ListView(
                  children: [
                    _buildInfoCard("NIK", dataSiswa?["NIK"]),
                    _buildInfoCard("Nama Lengkap", dataSiswa?["nama_lengkap"]),
                    _buildInfoCard("Jenis Kelamin", dataSiswa?["jenis_kelamin"]),
                    _buildInfoCard("Tempat Lahir", dataSiswa?["tempat_lahir"]),
                    _buildInfoCard("Tanggal Lahir", dataSiswa?["tanggal_lahir"]),
                    _buildInfoCard("Agama", dataSiswa?["agama"]),
                    _buildInfoCard("Alamat", dataSiswa?["alamat"]),
                    _buildInfoCard("Kelurahan", dataSiswa?["kelurahan"]),
                    _buildInfoCard("Kecamatan", dataSiswa?["kecamatan"]),
                  ],
                ),
                ),

                // ====== Tab Nilai ======
                Container(
                color: Color(0xFFfaf3e9),
                child: ListView.builder(
                  itemCount: nilaiSiswa.length,
                  itemBuilder: (context, index) {
                    final nilai = nilaiSiswa[index];
                    return Card(
                      margin: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Semester ${nilai["semester"]}",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D3B66),
                              ),
                            ),
                            const Divider(),
                            _buildInfoCard("Bahasa Indonesia", nilai["bahasa_indonesia"]),
                            _buildInfoCard("Bahasa Inggris", nilai["bahasa_inggris"]),
                            _buildInfoCard("Matematika", nilai["matematika"]),
                            _buildInfoCard("IPA", nilai["IPA"]),
                            _buildInfoCard("IPS", nilai["IPS"]),
                            _buildInfoCard("PPKn", nilai["PPKn"]),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                ),
              ],
            ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildProfileContent(),
    );
  }
  
}
