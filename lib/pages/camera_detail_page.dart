import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CameraDetailPage extends StatefulWidget {
  final int camNumber;
  final Uint8List? frame;
  final String status;
  final int area;

  const CameraDetailPage({
    super.key,
    required this.camNumber,
    required this.frame,
    required this.status,
    required this.area,
  });

  @override
  State<CameraDetailPage> createState() => _CameraDetailPageState();
}

class _CameraDetailPageState extends State<CameraDetailPage> {
  List<FlSpot> historyData = [];
  Timer? historyTimer;
  double timeCounter = 0;
  double brightness = 1.0;

  @override
  void initState() {
    super.initState();

    /// Simulasi histori (bisa diganti dari backend nanti)
    historyTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      setState(() {
        timeCounter += 2;
        historyData.add(
          FlSpot(timeCounter, widget.area.toDouble()),
        );

        if (historyData.length > 20) {
          historyData.removeAt(0);
        }
      });
    });
  }

  @override
  void dispose() {
    historyTimer?.cancel();
    super.dispose();
  }

  Color getStatusColor() {
    switch (widget.status) {
      case "Sepi":
        return Colors.green;
      case "Sedang":
        return Colors.orange;
      case "Padat":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF4F6FA),
      appBar: AppBar(
        title: Text("Detail Kamera ${widget.camNumber}"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// VIDEO / FRAME BESAR
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
             child: widget.frame != null
    ? ColorFiltered(
        colorFilter: ColorFilter.matrix([
          brightness, 0, 0, 0, 0,
          0, brightness, 0, 0, 0,
          0, 0, brightness, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: Image.memory(
          widget.frame!,
          height: 250,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      )
                  : Container(
                      height: 250,
                      color: Colors.black12,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
            ),

            const SizedBox(height: 16),
            Container(
  padding: const EdgeInsets.all(12),
  decoration: BoxDecoration(
    color: Colors.black54,
    borderRadius: BorderRadius.circular(16),
  ),
  child: Column(
    children: [
      const Text(
        "Brightness",
        style: TextStyle(color: Colors.white),
      ),
      Slider(
        min: 0.5,
        max: 1.8,
        value: brightness,
        onChanged: (v) {
          setState(() => brightness = v);
        },
      ),
    ],
  ),
),

            /// STATUS CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: getStatusColor().withOpacity(0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Status: ${widget.status}",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: getStatusColor(),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Area Deteksi: ${widget.area}",
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Jumlah Objek Terdeteksi: ${widget.area ~/ 1000}",
                    style: const TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// GRAFIK KEPADATAN
            Container(
              height: 250,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  )
                ],
              ),
              child: LineChart(
                LineChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: historyData,
                      isCurved: true,
                      barWidth: 3,
                      dotData: FlDotData(show: false),
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// HISTORY LIST
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Histori Kepadatan",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  ...historyData.reversed.map(
                    (e) => Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        "t=${e.x.toInt()}s  →  Area ${e.y.toInt()}",
                      ),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}