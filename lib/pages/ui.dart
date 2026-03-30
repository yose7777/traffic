import 'dart:math';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';

class SmoothCardScroll extends StatefulWidget {
  const SmoothCardScroll({super.key});

  @override
  State<SmoothCardScroll> createState() => _SmoothCardScrollState();
}

class _SmoothCardScrollState extends State<SmoothCardScroll>
    with SingleTickerProviderStateMixin {
  late AnimationController _ticker;

  double wheelAngle = 0;
  double velocity = 0;
  bool isSnapping = false;

  Position? userPosition;

  final List<Map<String, String>> hospitals = [
    {
      "name": "RSUP Dr. Soeradji Tirtonegoro",
      "lat": "-7.714247",
      "lng": "110.588532",
      "image": "assets/images.jpg",
      "logo": "assets/logo/rsup_logo.jpg",
    },
    {
      "name": "RSUD Bagas Waras Klaten",
      "lat": "-7.727598",
      "lng": "110.605697",
      "image": "assets/rsud_bagas_waras.jpg",
      "logo": "assets/logo/rsud_bagas_logo.jpg",
    },
    {
      "name": "RS Cakra Husada Klaten",
      "lat": "-7.705656",
      "lng": "110.606034",
      "image": "assets/rs_cakra_husada.jpg",
      "logo": "assets/logo/cakra_logo.jpg",
    },
    {
      "name": "RSU PKU Muhammadiyah Jatinom",
      "lat": "-7.651839",
      "lng": "110.596624",
      "image": "assets/rsu_pku_muhammadiyah.jpg",
      "logo": "assets/logo/pku_logo.jpg",
    },
    {
      "name": "RSU Islam Klaten",
      "lat": "-7.731624",
      "lng": "110.607876",
      "image": "assets/rsu_islam_klaten.jpg",
      "logo": "assets/logo/rsu_islam_logo.jpg",
    },
  ];

  List<Map<String, String>> filteredHospitals = [];

  @override
  void initState() {
    super.initState();
    getUserLocation();

    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(() {
        setState(() {
          wheelAngle += velocity;
          velocity *= 0.95;

          if (velocity.abs() < 0.00005 && !isSnapping) {
            snapToNearest();
          }
        });
      });

    _ticker.repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  int getNearestHospitalIndex() {
    if (userPosition == null || filteredHospitals.isEmpty) return 0;

    double shortest = 999999;
    int nearestIndex = 0;

    for (int i = 0; i < filteredHospitals.length; i++) {
      double dist = Geolocator.distanceBetween(
        userPosition!.latitude,
        userPosition!.longitude,
        double.parse(filteredHospitals[i]["lat"]!),
        double.parse(filteredHospitals[i]["lng"]!),
      );

      if (dist < shortest) {
        shortest = dist;
        nearestIndex = i;
      }
    }

    return nearestIndex;
  }

  Future<void> getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() => userPosition = position);

    filteredHospitals = hospitals.where((h) {
      double dist = Geolocator.distanceBetween(
            userPosition!.latitude,
            userPosition!.longitude,
            double.parse(h["lat"]!),
            double.parse(h["lng"]!),
          ) /
          1000;

      return dist <= 4;
    }).toList();

    if (filteredHospitals.isEmpty) {
      setState(() {
        filteredHospitals.add(hospitals[0]);
      });
    }

    int nearest = getNearestHospitalIndex();
    final double step = (2 * pi) / filteredHospitals.length;

    setState(() {
      wheelAngle = -nearest * step;
    });
  }

  double? calculateDistance(double hospitalLat, double hospitalLng) {
    if (userPosition == null) return null;

    return Geolocator.distanceBetween(
          userPosition!.latitude,
          userPosition!.longitude,
          hospitalLat,
          hospitalLng,
        ) /
        1000;
  }

  void snapToNearest() {
    if (filteredHospitals.isEmpty) return;

    isSnapping = true;
    final double step = (2 * pi) / filteredHospitals.length;
    wheelAngle = (wheelAngle / step).round() * step;
    velocity = 0;

    Future.delayed(const Duration(milliseconds: 200), () {
      isSnapping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (filteredHospitals.isEmpty) {
      return const Center(
        child: Text(
          "Tidak ada RS dalam radius 4 km",
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      );
    }

    final size = MediaQuery.of(context).size;
    final double radius = size.height * 0.13;

    int activeIndex = (-wheelAngle / (2 * pi / filteredHospitals.length))
        .round()
        .abs() %
        filteredHospitals.length;

    int nearestIndex = getNearestHospitalIndex();

    double? distance = calculateDistance(
      double.parse(filteredHospitals[activeIndex]["lat"]!),
      double.parse(filteredHospitals[activeIndex]["lng"]!),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xff064E3B),
              Color(0xff059669),
              Color(0xff6EE7B7),
            ],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: GestureDetector(
                onVerticalDragUpdate: (details) {
                  wheelAngle += details.delta.dy * 0.01;
                },
                onVerticalDragEnd: (details) {
                  velocity = details.velocity.pixelsPerSecond.dy * 0.000004;
                },
                child: Stack(
                  children: List.generate(
                    filteredHospitals.length,
                    (index) => buildItem(
                      index,
                      radius,
                      size.width * 0.20,
                      size.height / 2,
                      activeIndex,
                      nearestIndex,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              flex: 3,
              child: Container(
                margin: const EdgeInsets.all(10),
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.85),
                      const Color(0xffDBEAFE).withOpacity(0.7),
                    ],
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ⭐ PANEL LOGO (FIX BACKGROUND DOUBLE)
                      AnimatedContainer(
                        duration: Duration(milliseconds: 400),
                        height: 150,
                        width: double.infinity,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFE8FFF4),
                                    Color(0xFFD9F7E9),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 18,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                            ),

                            // FIX LOGO ————————————————
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 12,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: Image.asset(
                                    filteredHospitals[activeIndex]["logo"]!,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),

                      if (activeIndex == nearestIndex)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star, color: Colors.white, size: 18),
                              SizedBox(width: 6),
                              Text(
                                "Terdekat",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 20),

                      Text(
                        filteredHospitals[activeIndex]["name"]!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      SizedBox(height: 12),

                      if (distance != null)
                        Row(
                          children: [
                            const Icon(Icons.location_on,
                                color: Colors.red, size: 18),
                            SizedBox(width: 6),
                            Text(
                              "${distance.toStringAsFixed(2)} km dari lokasi",
                              style: const TextStyle(
                                color: Colors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                      SizedBox(height: 25),

                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff14B8A6),
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 28),
                        ),
                      onPressed: () async {
  final lat = filteredHospitals[activeIndex]["lat"];
  final lng = filteredHospitals[activeIndex]["lng"];

  final Uri url = Uri.parse(
    "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
  );

  if (await canLaunchUrl(url)) {
    await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );
  }
},
                        icon: const Icon(Icons.map_outlined, color: Colors.white),
                        label: const Text(
                          "Buka di Maps",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildItem(
    int index,
    double radius,
    double centerX,
    double centerY,
    int activeIndex,
    int nearestIndex,
  ) {
    final double step = (2 * pi) / filteredHospitals.length;
    double angle = index * step + wheelAngle;

    final double x = centerX;
    final double y = centerY + radius * sin(angle);
    final double depth = cos(angle);

    final bool isActive = index == activeIndex;
    final bool isNearest = index == nearestIndex;

    final double scale =
        isActive ? 1.25 : (1 + depth * 0.3).clamp(0.6, 1.0);

    final double opacity =
        isActive ? 1.0 : (0.5 + depth * 0.5).clamp(0.4, 0.8);

    return Positioned(
      left: x - 70,
      top: y - 55,
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            transform: Matrix4.identity()..scale(scale),
            child: Opacity(
              opacity: opacity,
              child: Container(
                width: 130,
                height: 110,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: isActive
                      ? Border.all(
                          color: Colors.blueAccent,
                          width: 3,
                        )
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    filteredHospitals[index]["image"]!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),

          if (isNearest)
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.navigation, size: 14, color: Colors.white),
                    SizedBox(width: 3),
                    Text(
                      "Dekat",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}