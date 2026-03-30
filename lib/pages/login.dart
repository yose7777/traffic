import 'package:flutter/material.dart';
import 'package:my_app/pages/config_page.dart';
import '../service/authservice.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final emailC = TextEditingController();
  final passC = TextEditingController();
  final auth = AuthService();

  bool loading = false;

  Future<void> login() async {
    try {

      setState(() => loading = true);

      await auth.login(
        emailC.text.trim(),
        passC.text.trim(),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>  ConfigPage(),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login gagal")),
      );

    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

   return Scaffold(
  backgroundColor: const Color(0xFFDCEDec),

  body: Container(
    width: double.infinity,
    height: double.infinity,

    decoration: const BoxDecoration(
      color: Color(0xFFDCEDec),
    ),

        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const SizedBox(height: 60),

               const SizedBox(height: 40),

Center(
  child: Image.asset(
      "assets/traffic_smart_logo.jpg",
    height: 120,
  ),
),

const SizedBox(height: 20),

const Center(
  child: Text(
    "NEXTGEN",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        color: Colors.black87,

                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Center(
                    child: Text(
                      "Traffic System",
                      style: TextStyle(
                        color: Colors.black54,

                        letterSpacing: 2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),

                  const Center(
                    child: Text(
                      "Login",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                       color: Colors.black87,

                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    "Email address",
                    style: TextStyle(
                      color: Colors.black54,

                    ),
                  ),

                  const SizedBox(height: 8),

                  /// EMAIL
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: Colors.blueAccent,
                        width: 1.8,
                      ),
                    ),
                    child: TextField(
                      controller: emailC,
                    style: const TextStyle(color: Colors.black87),

                      decoration: const InputDecoration(
                        hintText: "Enter your email",
                        hintStyle: TextStyle(color: Colors.black38),

                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    "Password",
                    style: TextStyle(
                     color: Colors.black54,

                    ),
                  ),

                  const SizedBox(height: 8),

                  /// PASSWORD
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(
                        color: Colors.blueAccent,
                        width: 1.8,
                      ),
                    ),
                    child: TextField(
                      controller: passC,
                      obscureText: true,
                      style: const TextStyle(color: Colors.black87),

                      decoration: const InputDecoration(
                        hintText: "Enter your password",
                       hintStyle: TextStyle(color: Colors.black38),

                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  /// LOGIN BUTTON
                  Container(
                    width: double.infinity,
                    height: 55,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Colors.blueAccent,
                          Color(0xff1565C0),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueAccent.withOpacity(0.6),
                          blurRadius: 18,
                          spreadRadius: 1,
                        )
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: loading ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Log in",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                               color: Colors.black87,

                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Center(
                    child: Text(
                      "Secure Smart Traffic Monitoring",
                      style: TextStyle(
                       color: Colors.black45,


                        fontSize: 12,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
