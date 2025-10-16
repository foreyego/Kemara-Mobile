import 'dart:async';
import 'package:flutter/material.dart';
import 'dashboard.dart'; // import your guest dashboard
import 'nav_bottom.dart'; // import your guest dashboard

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _logoAnimation;

  @override
  void initState() {
    super.initState();

    // Animation setup
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoAnimation = Tween<Offset>(
      begin: const Offset(0, 1), // start from bottom
      end: const Offset(0, 0),   // move to center
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _controller.forward();

    // Simulate data loading for 3 seconds
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const NavBottom()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFfaf3e9), // Light background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated logo
            SlideTransition(
              position: _logoAnimation,
              child: Image.asset(
                "assets/logo.jpeg",
                width: 180,
                height: 180,
              ),
            ),
            const SizedBox(height: 40),
            // Loading indicator
            const CircularProgressIndicator(
              color: Color(0xFF0D3B66), // Blue accent
              strokeWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
