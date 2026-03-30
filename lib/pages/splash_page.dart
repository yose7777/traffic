import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'introduction.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    _fadeController.forward();

  Timer(const Duration(seconds: 5), () {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const IntroductionPage()),
  );
});
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          alignment: Alignment.center,
          children: [

            // 🌌 Dark Futuristic Gradient Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0F2027),
                    Color(0xFF1A2A3A),
                    Color(0xFF2C5364),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // 🏙 City Skyline Background (Glow & Transparent)
            Opacity(
              opacity: 0.25,
              child: Lottie.asset(
                'assets/city_skyline.json',
                width: double.infinity,
                fit: BoxFit.cover,
                repeat: true,
              ),
            ),

            // 🚦 Main Content
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Traffic Light Animation
               Lottie.asset(
'assets/traffic_light.json',
  width: 180,
  height: 180,
  repeat: true,
),

                const SizedBox(height: 40),

                // 🔥 NEXTGEN (Glow Effect)
                Text(
                  "NEXTGEN",
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 20,
                        color: Colors.blueAccent.withOpacity(0.8),
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle
                const Text(
                  "Traffic System",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}