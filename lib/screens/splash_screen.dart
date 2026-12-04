
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color cream = Color(0xFFF5EBDD);
  static const Color darkGreen = Color(0xFF203D30);
  static const Color sage = Color(0xFF849078);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.pushReplacementNamed(context, '/login');
      },
      child: Scaffold(
        backgroundColor: cream,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo Oldroll tanpa background
                  Image.asset(
                    'assets/images/image.png',
                    width: 190,
                    height: 190,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 25),

                  // Nama aplikasi
                  Text(
                    'Oldroll',
                    style: GoogleFonts.dancingScript(
                      fontSize: 58,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Tagline
                  Text(
                    'Capture Your Timeless Moments',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunitoSans(
                      fontSize: 14,
                      letterSpacing: 1.2,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 65),

                  // Petunjuk masuk
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.touch_app_outlined,
                        color: sage,
                        size: 20,
                      ),

                      const SizedBox(width: 8),

                      Text(
                        'Tap to Get Started',
                        style: GoogleFonts.nunitoSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: sage,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}