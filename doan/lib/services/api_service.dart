import 'dart:convert';
import 'package:doan/models/land_model.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:3001';

  static Future<List<LandModel>> fetchLands() async {
    final response = await http.get(Uri.parse('$baseUrl/land-requests'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => LandModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load lands: ${response.statusCode}');
    }
  }

  static Future<LandModel> fetchLandById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/land-requests/$id'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return LandModel.fromJson(data);
    } else {
      throw Exception('Failed to load land: ${response.statusCode}');
    }
  }

  static Future<List<dynamic>> fetchUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Failed to load users: ${response.statusCode}');
    }
  }
}