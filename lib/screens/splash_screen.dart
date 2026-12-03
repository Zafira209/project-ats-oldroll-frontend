import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      // Sementara menuju halaman login
      Navigator.pushReplacementNamed(context, '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EBDD),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/image.png',
              width: 180,
              height: 150,
              fit: BoxFit.contain,
            ),

            const SizedBox(height: 15),

            Text(
              'Oldroll',
              style: GoogleFonts.dancingScript(
                fontSize: 52,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF203D30),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Capture Your Memories',
              style: GoogleFonts.nunitoSans(
                fontSize: 13,
                letterSpacing: 2,
                color: const Color(0xFF849078),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
