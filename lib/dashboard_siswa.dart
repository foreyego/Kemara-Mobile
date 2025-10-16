import 'dart:async';
import 'package:flutter/material.dart';
import 'auth_choice.dart';

class DashboardSiswa extends StatefulWidget {
  const DashboardSiswa({super.key});

  @override
  State<DashboardSiswa> createState() => _DashboardSiswaState();
}

class _DashboardSiswaState extends State<DashboardSiswa> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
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

  @override
  void initState() {
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFfaf3e9),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== HEADER =====
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              decoration: const BoxDecoration(
                color: Color(0xFFFfaf3e9),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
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
                              MaterialPageRoute(builder: (context) => const AuthChoicePage()),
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
                  const SizedBox(height: 10),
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
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Gambar
                                Image.asset(
                                  _images[index],
                                  fit: BoxFit.cover, // atau BoxFit.contain / fitWidth sesuai preferensi
                                ),

                                // Overlay teks dengan background opacity
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(8),
                                    color: Colors.black.withOpacity(0.5), // background 50%
                                    child: Text(
                                    _captions[index],
                                        style: const TextStyle(
                                        color: Colors.white, // teks 100% jelas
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
                        ),
                      );
                    },
                  ),
                ),


            const SizedBox(height: 20),
                    Text(
                      "🏫 About Kemara School",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D3B66),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "Kemara School is a place where students grow with knowledge, creativity, and character. "
                      "Our mission is to provide excellent education with modern facilities and supportive teachers.",
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "🎯 Vision & Mission",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D3B66),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "- To nurture students with strong character and global competence.\n"
                      "- To inspire creativity and innovation in every learner.\n"
                      "- To provide equal opportunities for academic and personal growth.",
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "🏢 Facilities",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D3B66),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "- Modern classrooms with multimedia support.\n"
                      "- Science and computer laboratories.\n"
                      "- Library and study halls.\n"
                      "- Sports and arts facilities.",
                      style: TextStyle(fontSize: 16),
                    ),
                    SizedBox(height: 20),
                    Text(
                      "📢 Announcements",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D3B66),
                      ),
                    ),
                    SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        title: Text("New Student Registration 2025 is OPEN"),
                        subtitle: Text("Register online through this app."),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        title: Text("Entrance Exam Date"),
                        subtitle: Text("Exam will be held on 10th September 2025."),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        title: Text("School Orientation"),
                        subtitle: Text("Orientation starts 20th September 2025."),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
