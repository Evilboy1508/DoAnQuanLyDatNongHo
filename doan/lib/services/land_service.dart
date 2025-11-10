import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/land_model.dart';

class LandService {
  static List<LandModel> allLands = [];
  static List<LandModel> approvedLands = [];
  static List<LandModel> pendingLands = [];

  static const String _baseUrl = "http://10.0.2.2:3001";

  /// Lấy danh sách tất cả vùng đất từ server
  static Future<List<LandModel>> fetchLands() async {
    final url = Uri.parse("$_baseUrl/land-requests");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          allLands = decoded.map<LandModel>((e) => LandModel.fromJson(e)).toList();
          approvedLands = allLands.where((e) => e.status == 'approved').toList();
          pendingLands = allLands.where((e) => e.status == 'pending').toList();
          return allLands;
        } else {
          throw Exception("Dữ liệu trả về không phải là danh sách: $decoded");
        }
      } else {
        throw Exception("Lỗi server: ${response.statusCode} - ${response.body}");
      }
    } catch (e) {
      print('❌ Lỗi fetchLands: $e');
      rethrow;
    }
  }

  /// Gửi yêu cầu tạo vùng đất mới lên server
  static Future<void> submitLand({
    required String name,
    required String userId,
    required String userEmail,
    required String regionName,
    required String location,
    required double area,
    required List<List<double>> polygonPoints,
    double? intersectionArea,
    String? forestType,
    String? cultivationTime,
    DateTime? startDate,
    DateTime? endDate,
    String? backgroundImage,
    int? forestCount,
    required String status,
  }) async {
    final url = Uri.parse("$_baseUrl/land-requests");

    if (polygonPoints.isEmpty) {
      throw ArgumentError("polygonPoints không được để trống");
    }

    final polygonPointsJson = jsonEncode(polygonPoints);

    final body = jsonEncode({
      'name': name,
      'user_id': userId,
      'user_email': userEmail,
      'region_name': regionName,
      'location': location,
      'area': area,
      'polygon_points': polygonPointsJson,
      'intersection_area': intersectionArea,
      'forest_type': forestType ?? '',
      'status': status,
      'cultivation_time': cultivationTime,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'background_image': backgroundImage,
      'forest_count': forestCount,
    });

    print('✅ Submit request body: $body');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      print('✅ Submit response status: ${response.statusCode}');
      print('✅ Submit response body: ${response.body}');

      if (response.statusCode == 201) {
        await fetchLands();
      } else {
        throw Exception(
          "❌ Lỗi gửi yêu cầu: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      print('❌ Submit error: $e');
      rethrow;
    }
  }

  /// Gửi yêu cầu phê duyệt vùng đất
  static Future<void> approveLand(String id) async {
    final url = Uri.parse("$_baseUrl/land-requests/$id");
    try {
      final response = await http.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'status': 'approved'}),
      );

      print('✅ Approve response status: ${response.statusCode}');
      print('✅ Approve response body: ${response.body}');

      if (response.statusCode == 200) {
        await fetchLands();
      } else {
        throw Exception(
          "❌ Lỗi phê duyệt: ${response.statusCode} - ${response.body}",
        );
      }
    } catch (e) {
      print('❌ Approve error: $e');
      rethrow;
    }
  }
}