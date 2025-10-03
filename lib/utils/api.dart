class Api {
static const String baseUrl = "http://192.168.8.42:8000/api";


  static Map<String, String> headers({String? token}) {
    if (token != null) {
      return {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token"
      };
    }
    return {
      "Content-Type": "application/json",
    };
  }
}
