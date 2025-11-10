import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class UserStorage {
  static Future<String> _getFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/user_data.json';
  }

  static Future<String> _getSessionFilePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/current_user.txt';
  }

  /// Lưu thêm một user mới (không ghi đè email đã tồn tại)
  static Future<void> saveUser({
    required String email,
    required String username,
    required String password,
  }) async {
    final file = File(await _getFilePath());
    List<dynamic> users = [];

    if (await file.exists()) {
      final contents = await file.readAsString();
      if (contents.isNotEmpty) {
        users = jsonDecode(contents);
      }
    }

    final isExist = users.any((u) => u['email'] == email.trim());
    if (isExist) return; // Email đã tồn tại

    users.add({
      'email': email.trim(),
      'username': username,
      'password': password,
    });

    await file.writeAsString(jsonEncode(users));
  }

  /// Trả về toàn bộ danh sách user
  static Future<List<Map<String, dynamic>>> loadUsers() async {
    final file = File(await _getFilePath());

    if (!await file.exists()) return [];

    final contents = await file.readAsString();
    if (contents.isEmpty) return [];

    final List<dynamic> jsonList = jsonDecode(contents);
    return jsonList.cast<Map<String, dynamic>>();
  }

  /// Kiểm tra thông tin đăng nhập
  static Future<bool> checkLogin({
    required String email,
    required String password,
  }) async {
    final users = await loadUsers();
    return users.any(
      (user) =>
          user['email'] == email.trim() &&
          user['password'] == password,
    );
  }

  /// Trả về user theo email hoặc null nếu không tìm thấy
  static Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final users = await loadUsers();
    try {
      return users.firstWhere(
        (user) => user['email'] == email.trim(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Lưu email user đang đăng nhập
  static Future<void> saveCurrentUser(String email) async {
    final file = File(await _getSessionFilePath());
    await file.writeAsString(email.trim());
  }

  /// Lấy email user đang đăng nhập
  static Future<String?> getCurrentUserEmail() async {
    final file = File(await _getSessionFilePath());
    if (!await file.exists()) return null;

    final email = await file.readAsString();
    return email.trim().isEmpty ? null : email.trim();
  }

  /// Xóa user đang đăng nhập
  static Future<void> clearCurrentUser() async {
    final file = File(await _getSessionFilePath());
    if (await file.exists()) {
      await file.delete();
    }
  }
}
