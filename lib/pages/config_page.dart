import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../theme/app_colors.dart';
import '../widgets/index.dart';
import 'home_page.dart';

// ================= INPUT IP =================
class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  _ConfigPageState createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _ipController = TextEditingController();
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _ipController.dispose();
    super.dispose();
  }

  Future<void> _navigateTo(Widget page) async {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: Duration(milliseconds: 500),
      ),
    );
  }

  bool _isValidUrl(String input) {
    if (input.isEmpty) return false;
    Uri? uri;
    try {
      uri = Uri.parse(input);
    } catch (_) {
      return false;
    }
    return uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  void _showToast(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : AppColors.success,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _saveIP() async {
    String ip = _ipController.text.trim();
    if (ip.isEmpty) {
      _showToast('IP cannot be empty', isError: true);
      return;
    }

    if (!_isValidUrl(ip)) {
      _showToast('Invalid URL. Include http:// or https://.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("ip", ip);
      await Future.delayed(Duration(milliseconds: 400));
      if (mounted) {
        await _navigateTo(HomePage(baseUrl: ip));
      }
    } catch (error) {
      _showToast('Could not save server IP. Try again.', isError: true);
      print('Error saving IP: $error');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        child: SafeArea(
          top: true,
          bottom: true,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: EdgeInsets.all(24),
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 40),
                      // Header
                      Center(
                        child: GradientIconContainer(
                          icon: Icons.settings_rounded,
                          containerSize: 80,
                          size: 40,
                        ),
                      ),
                      SizedBox(height: 32),
                      Center(
                        child: Text(
                          'Setup Server',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Configure your Django server connection',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.gray,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      SizedBox(height: 48),

                      // Form Card
                      GlassCard(
                        padding: EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Server IP Address',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.dark,
                              ),
                            ),
                            SizedBox(height: 12),
                            TextField(
                              controller: _ipController,
                              decoration: InputDecoration(
                                hintText: 'http://192.168.1.10:8000',
                                prefixIcon: Icon(
                                  Icons.link_rounded,
                                  color: AppColors.primary,
                                ),
                              ),
                              keyboardType: TextInputType.url,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Enter the full URL including port number',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.gray,
                              ),
                            ),
                            SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: GradientButton(
                                text: 'Connect & Continue',
                                icon: Icons.arrow_forward_rounded,
                                onPressed: _saveIP,
                                isLoading: _isLoading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}