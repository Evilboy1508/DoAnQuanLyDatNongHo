// ignore: unused_import
import 'dart:convert';

class LandModel {
  final String id;
  final String regionName;
  final String? location;
  final double area;
  final double? intersectionArea;
  final String? forestType;
  final List<List<double>> polygonPoints; // Vùng canh tác
  final List<List<double>>? intersectionPolygon; // Vùng giao cắt
  final List<List<double>>? forestPolygons; // Vùng rừng
  final String status;
  final String? userId;
  final String? userEmail;
  final DateTime createdAt;
  final String? cultivationTime;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? backgroundImage;
  final int? forestCount;
  final String? name;

  LandModel({
    required this.id,
    required this.regionName,
    this.location,
    required this.area,
    this.intersectionArea,
    this.forestType,
    required this.polygonPoints,
    this.intersectionPolygon,
    this.forestPolygons,
    required this.status,
    this.userId,
    this.userEmail,
    required this.createdAt,
    this.cultivationTime,
    this.startDate,
    this.endDate,
    this.backgroundImage,
    this.forestCount,
    this.name,
  });

  factory LandModel.fromJson(Map<String, dynamic> json) {
    List<List<double>> polygonPoints = [];
    List<List<double>>? intersectionPolygon;
    List<List<double>>? forestPolygons;

    try {
      final polygonData = json['polygon_points'];
      if (polygonData != null) {
        if (polygonData is String) {
          final decodedPoints = jsonDecode(polygonData) as List<dynamic>;
          polygonPoints = decodedPoints.map<List<double>>((point) {
            if (point is List<dynamic> && point.length >= 2) {
              return [point[0] as num, point[1] as num]
                  .map((coord) => coord.toDouble())
                  .toList();
            }
            return <double>[]; // Giá trị mặc định nếu không hợp lệ
          }).toList();
        } else if (polygonData is List<dynamic>) {
          polygonPoints = polygonData.map<List<double>>((point) {
            if (point is List<dynamic> && point.length >= 2) {
              return [point[0] as num, point[1] as num]
                  .map((coord) => coord.toDouble())
                  .toList();
            }
            return <double>[]; // Giá trị mặc định nếu không hợp lệ
          }).toList();
        } else {
          print("❌ Dữ liệu polygon_points không phải chuỗi hoặc danh sách: $polygonData");
        }
      }

      // Xử lý intersectionPolygon
      final intersectionData = json['intersectionPolygon'];
      if (intersectionData != null) {
        if (intersectionData is String) {
          final decodedIntersection = jsonDecode(intersectionData) as List<dynamic>;
          intersectionPolygon = decodedIntersection.map<List<double>>((point) {
            if (point is List<dynamic> && point.length >= 2) {
              return [point[0] as num, point[1] as num]
                  .map((coord) => coord.toDouble())
                  .toList();
            }
            return <double>[]; // Giá trị mặc định nếu không hợp lệ
          }).toList();
        } else if (intersectionData is List<dynamic>) {
          intersectionPolygon = intersectionData.map<List<double>>((point) {
            if (point is List<dynamic> && point.length >= 2) {
              return [point[0] as num, point[1] as num]
                  .map((coord) => coord.toDouble())
                  .toList();
            }
            return <double>[]; // Giá trị mặc định nếu không hợp lệ
          }).toList();
        }
      }

      // Xử lý forestPolygons
      final forestData = json['forestPolygons'];
      if (forestData != null) {
        if (forestData is String) {
          final decodedForest = jsonDecode(forestData) as List<dynamic>;
          forestPolygons = decodedForest.expand((poly) {
            if (poly is List<dynamic>) {
              return [poly.map<List<double>>((point) {
                if (point is List<dynamic> && point.length >= 2) {
                  return [point[0] as num, point[1] as num]
                      .map((coord) => coord.toDouble())
                      .toList();
                }
                return <double>[]; // Giá trị mặc định nếu không hợp lệ
              }).toList()];
            }
            return <List<double>>[];
          }).cast<List<double>>().toList();
        } else if (forestData is List<dynamic>) {
          forestPolygons = forestData.expand((poly) {
            if (poly is List<dynamic>) {
              return [poly.map<List<double>>((point) {
                if (point is List<dynamic> && point.length >= 2) {
                  return [point[0] as num, point[1] as num]
                      .map((coord) => coord.toDouble())
                      .toList();
                }
                return <double>[]; // Giá trị mặc định nếu không hợp lệ
              }).toList()];
            }
            return <List<double>>[];
          }).cast<List<double>>().toList();
        }
      }
    } catch (e) {
      print("❌ Lỗi khi đọc dữ liệu không gian: $e");
    }

    return LandModel(
      id: json['id']?.toString() ?? '',
      regionName: json['region_name']?.toString() ?? '',
      location: json['location']?.toString(),
      area: double.tryParse(json['area']?.toString() ?? '') ?? 0.0,
      intersectionArea: double.tryParse(json['intersection_area']?.toString() ?? ''),
      forestType: json['forest_type']?.toString(),
      polygonPoints: polygonPoints,
      intersectionPolygon: intersectionPolygon,
      forestPolygons: forestPolygons,
      status: json['status']?.toString() ?? 'pending',
      userId: json['user_id']?.toString(),
      userEmail: json['user_email']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
      cultivationTime: json['cultivation_time']?.toString(),
      startDate: DateTime.tryParse(json['start_date']?.toString() ?? ''),
      endDate: DateTime.tryParse(json['end_date']?.toString() ?? ''),
      backgroundImage: json['background_image']?.toString(),
      forestCount: int.tryParse(json['forest_count']?.toString() ?? ''),
      name: json['name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'region_name': regionName,
      'location': location,
      'area': area,
      'intersection_area': intersectionArea,
      'forest_type': forestType,
      'polygon_points': jsonEncode(polygonPoints),
      'intersectionPolygon': intersectionPolygon != null ? jsonEncode(intersectionPolygon) : null,
      'forestPolygons': forestPolygons != null ? jsonEncode(forestPolygons) : null,
      'status': status,
      'user_id': userId,
      'user_email': userEmail,
      'created_at': createdAt.toIso8601String(),
      'cultivation_time': cultivationTime,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'background_image': backgroundImage,
      'forest_count': forestCount,
      'name': name,
    };
  }
}