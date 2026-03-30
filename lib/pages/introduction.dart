import 'package:flutter/material.dart';
import 'login.dart';

class IntroductionPage extends StatelessWidget {
  const IntroductionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCEDec), // background abu muda

      body: SafeArea(
        child: Column(
          children: [

            const SizedBox(height: 20),

            /// CARD PUTIH
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),

                child: Column(
                  children: [

                    /// GAMBAR PERSIMPANGAN
                    Container(
                      height: 260,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        image: const DecorationImage(
                          image: AssetImage("assets/traffic_logo.jpg"),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// TITLE + ICON LAMPU
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        _trafficLamp(),

                        const SizedBox(width: 10),

                        const Text(
                          "TRAFFIC LIGHT",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),

                        const SizedBox(width: 10),

                        _trafficLamp(),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// DESKRIPSI
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        "Aplikasi Smart Traffic Light adalah perangkat lunak yang digunakan untuk memantau, mengontrol, dan mengatur sistem lampu lalu lintas pintar agar dapat bekerja secara otomatis dan efisien, terutama dalam memberikan prioritas kepada kendaraan darurat.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                   const SizedBox(height: 25),


                    /// BUTTON LOGIN
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          );
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDCEDec),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),

                        child: const Text(
                          "Log in",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// ICON LAMPU LALU LINTAS
  Widget _trafficLamp() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: const [
          CircleAvatar(radius: 6, backgroundColor: Colors.red),
          SizedBox(width: 4),
          CircleAvatar(radius: 6, backgroundColor: Colors.yellow),
          SizedBox(width: 4),
          CircleAvatar(radius: 6, backgroundColor: Colors.green),
        ],
      ),
    );
  }
}
