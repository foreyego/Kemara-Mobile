import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'registerA.dart';
import 'registerB.dart';
import 'registerC.dart';
import 'aktivasi_akun.dart'; // pastikan import ini ada

class RegisterHeaderPage extends StatefulWidget {
  const RegisterHeaderPage({super.key});

  @override
  State<RegisterHeaderPage> createState() => _RegisterHeaderPageState();
}

class _RegisterHeaderPageState extends State<RegisterHeaderPage> {
  final PageController _pageController = PageController();
  int currentStep = 0;

  // simpan semua data dari step form
  final Map<String, dynamic> formData = {};

  // key untuk akses state RegisterStepA
  final GlobalKey<RegisterStepAState> stepAKey = GlobalKey<RegisterStepAState>();
  final GlobalKey<RegisterStepCState> stepCKey = GlobalKey<RegisterStepCState>();


  late final List<Widget> steps;

  @override
  void initState() {
    super.initState();
    steps = [
      RegisterStepA(key: stepAKey, onSaved: (data) {
        formData.addAll(data);
      }),
      RegisterStepB(
        onSaved: (data) {
          formData.addAll(data);
        },
        formData: formData,
      ),
      RegisterStepC(
        key: stepCKey,
        onSaved: (data) {
        formData.addAll(data);
      },
      formData: formData,
      ),
    ];
  }

  Future<void> nextStep() async {
    if (currentStep == 0) {
      final stepAState = stepAKey.currentState!;
      if (stepAState.formKey.currentState!.validate()) {
        final isValid = await stepAState.validateData();
        if (isValid) {
          setState(() => currentStep++);
          _pageController.nextPage(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
          );
        }
      }
    } else if (currentStep == 1) {
        // langsung lanjut tanpa cek semua dokumen
        setState(() => currentStep++);
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      } else {
      // Step terakhir
        final stepCState = stepCKey.currentState;
          if (stepCState != null) {
            stepCState.submitData();
                }
        _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void prevStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFfaf3e9),
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER + STEPPER =====
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.black87),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Column(
                        children: [
                          Image.asset("assets/logo_kemara.png", height: 40),
                          const SizedBox(height: 4),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      "Form Pengajuan Akun Peserta Didik",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0D3B66),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stepper Progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(steps.length, (index) {
                      final isActive = index == currentStep;
                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: isActive ? Colors.orange : Colors.orange[200],
                            child: Text(
                              "${index + 1}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (index < steps.length - 1)
                            Container(
                              width: 120,
                              height: 2,
                              color: Colors.orange[300],
                            ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),

            // ===== FORM (SLIDE TRANSITION) =====
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: steps,
              ),
            ),
          ],
        ),
      ),

      // ===== NAVIGATION BUTTONS =====
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: prevStep,
                  child: const Text("Kembali"),
                ),
              ),
            if (currentStep > 0) const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: nextStep,
                child: Text(
                  currentStep == steps.length - 1 ? "Selesai" : "Lanjut",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
