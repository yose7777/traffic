class MonitoringService {
  final String baseUrl;

  MonitoringService(this.baseUrl);

  Future<dynamic> fetchData() async {
    // contoh:
    // GET $baseUrl/get_data/
  }

  Future<void> triggerEmergency(int cam) async {
    // contoh:
    // POST $baseUrl/set_emergency/
  }

  Future<void> updateThreshold(
    int cam,
    int threshold,
    int sedangLimit,
    int padatLimit,
  ) async {
    // endpoint sesuai backend kamu
  }
}