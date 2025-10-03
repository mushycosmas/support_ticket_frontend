import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api.dart';
import 'auth_service.dart';

class TicketService {
  final AuthService _authService = AuthService();

  /// Fetch all tickets
  Future<List<dynamic>> getTickets() async {
    final token = await _authService.getToken();
    final response = await http.get(
      Uri.parse("${Api.baseUrl}/tickets"),
      headers: Api.headers(token: token),
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      // API returns a raw list
      return body is List ? body : [];
    } else {
      throw Exception("Failed to load tickets: ${response.statusCode}");
    }
  }

  /// Create ticket
  Future<Map<String, dynamic>> createTicket(String title, String description) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse("${Api.baseUrl}/tickets"),
      headers: Api.headers(token: token),
      body: jsonEncode({"title": title, "description": description}),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      // API returns a single ticket object
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Failed to create ticket: ${response.body}");
    }
  }

  /// Update ticket
  Future<Map<String, dynamic>> updateTicket(int id, String title, String description) async {
    final token = await _authService.getToken();
    final response = await http.put(
      Uri.parse("${Api.baseUrl}/tickets/$id"),
      headers: Api.headers(token: token),
      body: jsonEncode({"title": title, "description": description}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Failed to update ticket: ${response.body}");
    }
  }

  /// Delete ticket
  Future<void> deleteTicket(int id) async {
    final token = await _authService.getToken();
    final response = await http.delete(
      Uri.parse("${Api.baseUrl}/tickets/$id"),
      headers: Api.headers(token: token),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to delete ticket: ${response.body}");
    }
  }

  /// Get AI suggestion
  Future<String> getAISuggestion(int id) async {
    final token = await _authService.getToken();
    final response = await http.post(
      Uri.parse("${Api.baseUrl}/tickets/$id/suggest"),
      headers: Api.headers(token: token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // your API should return { "ai_suggestion": "..." }
      return data['ai_suggestion'] ?? 'No suggestion available';
    } else {
      throw Exception("Failed to get AI suggestion: ${response.body}");
    }
  }
}
