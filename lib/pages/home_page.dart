import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';
import '../service/api_service.dart';
import '../widgets/index.dart';
import 'config_page.dart';
import 'ui.dart';
import '../widgets/delay_chart.dart';

// ================= HOME PAGE =================
class HomePage extends StatefulWidget {
  final String baseUrl;

  const HomePage({super.key, required this.baseUrl});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late ApiService _apiService;
  late Timer _dataRefreshTimer;

  Map<String, dynamic> _trafficData = {};
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService(baseUrl: widget.baseUrl);

    _controller = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    _loadInitialData();
    _setupDataRefreshTimer();
  }

  @override
  void dispose() {
    _controller.dispose();
    _dataRefreshTimer.cancel();
    super.dispose();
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

  void _setupDataRefreshTimer() {
    _dataRefreshTimer = Timer.periodic(Duration(seconds: 5), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      await _loadTrafficData();
    });
  }

  Future<void> _loadInitialData() async {
    await _loadTrafficData();
  }

  Future<void> _loadTrafficData() async {
    try {
      final data = await _apiService.fetchTrafficData();
      if (mounted) {
        setState(() {
          _trafficData = data ?? {};
        });
      }
    } catch (e) {
      if (mounted) {
        _showToast('Failed to refresh traffic data.', isError: true);
      }
      print("Error loading traffic data: $e");
    }
  }

  Future<void> _handleEmergency(int cameraId) async {
    try {
      await _apiService.triggerEmergency(cameraId);
      _showToast('Emergency signal sent to camera $cameraId');
      await _loadTrafficData();
    } catch (e) {
      _showToast('Emergency action failed for camera $cameraId', isError: true);
      print("Error triggering emergency: $e");
    }
  }

  void _showSettingsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            SizedBox(height: 24),
            SettingItem(
              icon: Icons.link_off_rounded,
              title: 'Change Server',
              subtitle: 'Configure a different server IP',
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove("ip");
                Navigator.of(context).pop();
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, __, ___) => ConfigPage(),
                    transitionsBuilder: (_, animation, __, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                  ),
                );
              },
            ),
            SizedBox(height: 12),
            SettingItem(
              icon: Icons.info_outline_rounded,
              title: 'About',
              subtitle: 'Traffic Monitor v1.0',
              onTap: () {},
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: _buildPageContent(),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildPageContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return SmoothCardScroll();
      case 2:
        return _buildAlertsPage();
      case 3:
        return _buildProfilePage();
      default:
        return _buildHomePage();
    }
  }

  Widget _buildHomePage() {
    return Column(
      children: [
        // Custom App Bar
        Padding(
          padding: EdgeInsets.all(20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Traffic Monitor',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  SizedBox(height: 4),
                  StatusIndicator(color: AppColors.success, label: 'Connected'),
                ],
              ),
              GestureDetector(
                onTap: _showSettingsDialog,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.15),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(Icons.settings_rounded, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),

        // Camera List
  Expanded(
  child: ListView(
    padding: EdgeInsets.symmetric(horizontal: 20),
    children: [
      // CAMERA LIST
      for (int i = 0; i < 4; i++)
        Builder(
          builder: (context) {
            final id = i + 1;
            final data = _trafficData["$id"] ?? {};
            return CameraCard(
              cameraId: id,
              cameraData: data,
              onEmergencyPressed: () => _handleEmergency(id),
            );
          },
        ),

      SizedBox(height: 16),

      // 🔥 INI YANG KURANG DARI TADI
      DelayChart(),

      SizedBox(height: 40),
    ],
  ),
),
      ],
    );
  }

  Widget _buildStatsPage() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Statistics',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20),
            children: [
              _buildStatCard('Total Cameras', '4', AppColors.primary),
              _buildStatCard('Active Alerts', '0', AppColors.warning),
              _buildStatCard('Avg Traffic', 'Medium', AppColors.success),
              _buildStatCard('System Uptime', '99.9%', AppColors.primary),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAlertsPage() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Alerts',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle_outline_rounded,
                  size: 64,
                  color: AppColors.success,
                ),
                SizedBox(height: 16),
                Text(
                  'No Active Alerts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'All cameras operating normally',
                  style: TextStyle(fontSize: 14, color: AppColors.gray),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfilePage() {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Profile',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 20),
            children: [
              _buildProfileItem('Admin User', 'Administrator'),
              _buildProfileItem('System Version', '1.0.0'),
              _buildProfileItem('Last Updated', 'Today'),
              _buildProfileItem('Backend Server', widget.baseUrl),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
            ),
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileItem(String label, String value) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.gray,
            ),
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              index: 0,
              selectedIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
            ),
            NavItem(
              icon: Icons.analytics_rounded,
              label: 'Stats',
              index: 1,
              selectedIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
            ),
            NavItem(
              icon: Icons.notifications_rounded,
              label: 'Alerts',
              index: 2,
              selectedIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
            ),
            NavItem(
              icon: Icons.person_rounded,
              label: 'Profile',
              index: 3,
              selectedIndex: _selectedIndex,
              onTap: (index) => setState(() => _selectedIndex = index),
            ),
          ],
        ),
      ),
    );
  }
}