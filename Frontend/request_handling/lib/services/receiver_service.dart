import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:request_handling/models/request.dart';

import '../utils/app_utils.dart';

class ReceiverService {

  Future<List<Request>> getPendingRequests(String token) async {
    final url = Uri.parse("$baseUrl/api/receiver/pending");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Request.fromMap(json)).toList();
      } else {
        throw Exception('Failed to fetch pending requests: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching pending requests: $e');
    }
  }

  Future<Request> getRequestById(String id, String token) async {
    final url = Uri.parse("$baseUrl/$id");

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Request.fromMap(data);
      } else {
        throw Exception('Request not found: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching request by ID: $e');
    }
  }

  Future<Request> confirmRequestItems(String requestId, List<Map<String, dynamic>> updatedItems, String token) async {
    final url = Uri.parse("$baseUrl/$requestId");

    try {
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          "items": updatedItems,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Request.fromMap(data);
      } else {
        throw Exception('Failed to confirm request items: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error confirming request items: $e');
    }
  }
}