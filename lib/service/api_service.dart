import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service untuk menangani semua API calls ke server Django
class ApiService {
  final String baseUrl;

  ApiService({required this.baseUrl});

  /// Mengambil data traffic monitoring dari server
  Future<Map<String, dynamic>> fetchTrafficData() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/get_data/"),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        // Amankan cast ke Map
        if (jsonData is Map) {
          return jsonData.cast<String, dynamic>();
        }
        return {};
      } else {
        throw Exception('Gagal mengambil data: ${response.statusCode}');
      }
    } catch (e) {
      print("ERROR fetchTrafficData: $e");
      rethrow;
    }
  }

  /// Memicu sistem darurat untuk kamera tertentu
  Future<void> triggerEmergency(int cameraId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/set_emergency/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"cam_id": cameraId}),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal memicu emergency: ${response.statusCode}');
      }
    } catch (e) {
      print("ERROR triggerEmergency: $e");
      rethrow;
    }
  }
}
