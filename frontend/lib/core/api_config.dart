class ApiConfig {
  static const String baseUrl = 'https://matchapearl.onrender.com';

  static int? currentUserId;
  static int? currentStaffId;
  static String? currentToken;

  static Map<String, String> get headers {
    final Map<String, String> h = {'Content-Type': 'application/json'};
    if (currentToken != null) {
      h['Authorization'] = 'Bearer $currentToken';
    }
    return h;
  }
}
