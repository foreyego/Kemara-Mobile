import 'package:flutter/material.dart';

class RegisterNotificationPage extends StatefulWidget {
  const RegisterNotificationPage({super.key});

  @override
  State<RegisterNotificationPage> createState() =>
      _RegisterNotificationPageState();
}

class _RegisterNotificationPageState extends State<RegisterNotificationPage>
    with TickerProviderStateMixin {
  late final AnimationController _iconController;
  late final AnimationController _cardController;
  late final AnimationController _buttonsController;

  late final Animation<double> _iconScale;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _buttonsSlide;
  late final Animation<double> _buttonsFade;

  @override
  void initState() {
    super.initState();

    // Icon animation
    _iconController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _iconScale = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _iconController, curve: Curves.elasticOut));

    // Card animation
    _cardController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));
    _cardFade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));

    // Buttons animation
    _buttonsController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _buttonsSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _buttonsController, curve: Curves.easeOut));
    _buttonsFade = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _buttonsController, curve: Curves.easeOut));

    // Jalankan animasi berurutan
    _iconController.forward().whenComplete(() {
      _cardController.forward().whenComplete(() {
        _buttonsController.forward();
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _cardController.dispose();
    _buttonsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5E1), // krem
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon dengan scale animation
              ScaleTransition(
                scale: _iconScale,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 100,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Card dengan slide + fade animation
              SlideTransition(
                position: _cardSlide,
                child: FadeTransition(
                  opacity: _cardFade,
                  child: Card(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: const [
                          Text(
                            'Pendaftaran Berhasil!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D3B66),
                            ),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Selamat! Kamu berhasil mendaftar.\nSilakan tunggu validasi admin.\nJika sudah divalidasi, info token aktivasi akan dikirimkan melalui email.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Buttons dengan slide + fade animation
              SlideTransition(
                position: _buttonsSlide,
                child: FadeTransition(
                  opacity: _buttonsFade,
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/aktivasi_akun');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Aktivasi Akun', style: TextStyle(fontSize: 16)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pushNamedAndRemoveUntil(
                                context, '/dashboard', (route) => false);
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: const BorderSide(color: Colors.orange, width: 2),
                          ),
                          child: const Text(
                            'Kembali ke Dashboard',
                            style: TextStyle(fontSize: 16, color: Colors.orange),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
