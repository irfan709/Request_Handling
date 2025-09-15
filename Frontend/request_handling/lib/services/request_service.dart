import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:request_handling/models/request.dart';
import 'package:request_handling/models/items.dart';

import '../utils/app_utils.dart';

class RequestService {
  Future<Request> createRequest(List<Items> items, String token) async {
    final url = Uri.parse("$baseUrl/api/requests");

    try {
      final List<Map<String, dynamic>> itemMaps = items
          .map((item) => {"name": item.name})
          .toList();

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({"items": itemMaps}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Request.fromMap(data);
      } else {
        throw Exception('Failed to create request: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating request: $e');
    }
  }

  Future<List<Request>> getUserRequests(String token) async {
    final url = Uri.parse("$baseUrl/api/requests");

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
        throw Exception(
          'Failed to fetch user requests: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching user requests: $e');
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
        throw Exception('Failed to fetch request: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching request by ID: $e');
    }
  }
}
