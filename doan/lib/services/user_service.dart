import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class UserService {
  final String baseUrl = 'http://10.0.2.2:3001';

  Future<void> createUser(UserModel user) async {
    final url = Uri.parse('$baseUrl/users');
    final jsonBody = json.encode(user.toJson());
    print('Request body: $jsonBody');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );
      print('Response body: ${response.body}');
      if (response.statusCode == 201) {
        print('✅ User created successfully');
      } else {
        print('❌ Failed to create user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error creating user: $e');
    }
  }

  Future<UserModel?> getUserById(String userId) async {
    if (userId.isEmpty) {
      print("⚠️ User ID is empty, skipping request.");
      return null;
    }
    final url = Uri.parse('$baseUrl/users/$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        if (decoded is Map<String, dynamic>) {
          return UserModel.fromJson(decoded);
        }
      } else {
        print('❌ Failed to fetch user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error fetching user by ID: $e');
    }
    return null;
  }

  Future<bool> updateUser(UserModel updatedUser, {required String userId}) async {
    if (userId.isEmpty) {
      print("⚠️ User ID is empty, cannot update.");
      return false;
    }
    final url = Uri.parse('$baseUrl/users/$userId');
    try {
      final jsonBody = json.encode(updatedUser.toJson());
      print('Request body: $jsonBody');
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonBody,
      );
      print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        print('✅ User updated successfully');
        return true;
      } else {
        print('❌ Failed to update user: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error updating user: $e');
    }
    return false;
  }

  Future<UserModel?> getUserByEmail(String email) async {
    if (email.isEmpty) {
      print("⚠️ Email is empty, skipping request.");
      return null;
    }

    final url = Uri.parse('$baseUrl/users/email/$email');
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Check if response is JSON before decoding
        if (response.headers['content-type']?.contains('application/json') ?? false) {
          final decoded = json.decode(response.body);
          if (decoded is Map<String, dynamic>) {
            return UserModel.fromJson(decoded);
          } else if (decoded is List && decoded.isNotEmpty) {
            return UserModel.fromJson(decoded[0]);
          } else {
            print('⚠️ Empty or unexpected JSON format');
          }
        } else {
          print('⚠️ Response is not JSON: ${response.body}');
        }
      } else if (response.statusCode == 404) {
        print('⚠️ User not found for email: $email');
      } else {
        print('❌ Failed to fetch user by email: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error fetching user by email: $e');
    }
    return null;
  }
}
