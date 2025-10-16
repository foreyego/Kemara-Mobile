import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'auth_choice.dart';
import 'profil.dart';
import 'package:shared_preferences/shared_preferences.dart';
//import 'hasil_seleksi.dart'; // <-- import halaman hasil seleksi
//import 'profil.dart'; // <-- import halaman profil

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _selectedIndex = 0;
  bool _isLoggedIn = false;

  Map<String, dynamic>? dashboardData;
  Timer? _timer;

  final List<String> _images = [
    "assets/slider1.png",
    "assets/slider2.png",
    "assets/slider3.png",
  ];

  final List<String> _captions = [
    "Pendaftaran Siswa Baru 2025 Telah Dibuka",
    "Ujian Masuk: 10 September 2025",
    "Orientasi Sekolah: 20 September 2025",
  ];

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

  @override
  void initState() {
    super.initState();

    _checkLoginStatus();
    _loadDashboard();

    // Timer untuk auto slide
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < _images.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkLoginStatus() async {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      setState(() {
        _isLoggedIn = prefs.getString('nisn') != null;
      });
    }

  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn'); // atau prefs.setBool('isLoggedIn', false);
  }

  Future<void> _loadDashboard() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final nisn = prefs.getString("nisn");

    if (nisn == null) return;

    var res = await http.post(
      Uri.parse("http://172.20.10.3/API_KemaraMobile/get_dashboard.php"),
      body: {"nisn": nisn},
    );

    var data = jsonDecode(res.body);
    if (data["status"] == true) {
      setState(() {
        dashboardData = data["data"];
      });
    }
  }
    
  // ==== DASHBOARD CONTENT ====
  Widget _buildDashboardContent() {
    return Scaffold(
      backgroundColor: Color(0xFFFfaf3e9),
      body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            decoration: const BoxDecoration(
              color: Color(0xFFFfaf3e9),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset("assets/logo_kemara.png", width: 100),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.person, color: Color(0xFF0D3B66)),
                    ),
                    if (!_isLoggedIn)
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFf28c27),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const AuthChoicePage()),
                        );
                      },
                      child: const Text(
                        "Login / Signup",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

        // ===== BODY CONTENT =====
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== IMAGE SLIDER =====
                  SizedBox(
                    height: 150,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _images.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  _images[index],
                                  fit: BoxFit.cover,
                                ),
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(8),
                                    color: Colors.black.withOpacity(0.5),
                                    child: Text(
                                      _captions[index],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // ===== DOT INDICATOR =====
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_images.length, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 12 : 8,
                        height: _currentPage == index ? 12 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? const Color(0xFF0D3B66)
                              : Colors.grey[400],
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),

                  const SizedBox(height: 20),

                  // ===== INFO PESERTA (Profil Header) =====
                  if (dashboardData != null) ...[
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Foto Profil
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: Colors.grey[400],
                              backgroundImage: dashboardData?["foto"] != null
                                  ? AssetImage("assets/images/profile.png") as ImageProvider
                                  : null,
                              child: dashboardData?["foto"] == null
                                  ? const Icon(Icons.person, size: 30, color: Colors.white)
                                  : null,
                            ),

                            const SizedBox(width: 16),

                            // Nama + No Peserta
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Halo, ${dashboardData?["nama_lengkap"] ?? "-"}",
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "No Peserta: ${dashboardData?["no_peserta"] ?? "-"}",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10), // padding lebih besar
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0D3B66),
                                  borderRadius: BorderRadius.circular(12), // opsional biar lebih halus
                                ),
                                alignment: Alignment.center, // biar teks di tengah
                                child: Text(
                                  "${dashboardData?["umur"] ?? "-"} th",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),

                          ],
                        ),
                      ),
                    ),

                    // ===== Nilai & Ranking (2 card dalam 1 baris) =====
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.show_chart, color: Colors.blueAccent, size: 30),
                                  const SizedBox(height: 8),
                                  Text(
                                    dashboardData?["rata_rata"].toString() ?? "-",
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  const Text("Rata-rata", style: TextStyle(color: Colors.black54)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.emoji_events, color: Colors.orangeAccent, size: 30),
                                  const SizedBox(height: 8),
                                  Text(
                                    "#${dashboardData?["ranking"] ?? "-"}",
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  const Text("Ranking", style: TextStyle(color: Colors.black54)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                    // ===== JADWAL PPDB =====
                    const Text(
                      "📅 Jadwal PPDB",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    buildScheduleItem("1 – 3 Mei 2025", "Pengumuman PSB Online"),
                    buildScheduleItem("4 – 15 Mei 2025", "Pendaftaran Online"),
                    buildScheduleItem("6 – 17 Mei 2025", "Verifikasi Berkas Online"),
                    buildScheduleItem("25 Mei 2025", "Pengumuman Hasil Seleksi"),
                    buildScheduleItem("26 – 30 Mei 2025", "Daftar Ulang Online"),
                    const SizedBox(height: 20),

                    // ===== PANDUAN DAFTAR =====
                    const Text(
                      "📝 Panduan Daftar",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    buildStepItem(1, "Akses laman web / aplikasi Kemara School"),
                    buildStepItem(2, "Lengkapi data diri & upload dokumen"),
                    buildStepItem(3, "Konfirmasi & cetak bukti pendaftaran"),
                    const SizedBox(height: 20),
                  

                  // ===== COPYRIGHT =====
                  Center(
                    child: Text(
                      "© 2025 Kemara School - Aura Anastasya. All rights reserved.",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// 🔹 Item Jadwal
Widget buildScheduleItem(String date, String description) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0D3B66),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              date,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(description, style: const TextStyle(color: Color(0xFF0D3B66),fontSize: 14, fontWeight: FontWeight.bold))),
        ],
      ),
    ),
  );
}

/// 🔹 Item Panduan
Widget buildStepItem(int step, String description) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(color: Color(0xFF0D3B66), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              step.toString(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(description, style: const TextStyle(color: Color(0xFF0D3B66), fontSize: 14, fontWeight: FontWeight.bold))),
        ],
      ),
    ),
  );
}

  // ==== BUILD UI DENGAN NAV ====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildDashboardContent(),
    );
  }
}
