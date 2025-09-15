import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:request_handling/models/items.dart';

import '../utils/app_utils.dart';

class ItemsService {

  Future<List<Items>> showItems() async {
    try {
      final url = Uri.parse("$baseUrl/api/items");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => Items.fromMap(e)).toList();
      } else {
        throw Exception('Failed to load items. Status code: ${response.statusCode}');
      }
    } catch (e) {
      return [];
    }
  }
}
