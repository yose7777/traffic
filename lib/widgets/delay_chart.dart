import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DelayChart extends StatelessWidget {
  const DelayChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 20),
      padding: const EdgeInsets.all(12),
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Delay Monitoring",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: LineChart(
              LineChartData(
                minY: 0.5,
                maxY: 1.0,
                gridData: FlGridData(show: true),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    dotData: FlDotData(show: false),
                    barWidth: 2,
                    spots: [
                      FlSpot(1, 0.55),
                      FlSpot(2, 0.82),
                      FlSpot(3, 0.66),
                      FlSpot(4, 0.97),
                      FlSpot(5, 0.73),
                      FlSpot(6, 0.52),
                      FlSpot(7, 0.89),
                      FlSpot(8, 0.76),
                      FlSpot(9, 0.68),
                      FlSpot(10, 0.59),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}