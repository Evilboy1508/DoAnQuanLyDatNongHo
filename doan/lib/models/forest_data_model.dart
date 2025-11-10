import 'package:latlong2/latlong.dart';

class ForestData {
  final String forestType;
  final double area;
  double intersectionArea;
  final List<LatLng> polygonPoints;
  bool isIntersecting;

  /// Polygon phần giao cắt
  final List<LatLng>? intersectionPolygon;

  ForestData({
    required this.forestType,
    required this.area,
    this.intersectionArea = 0.0,
    required this.polygonPoints,
    this.isIntersecting = false,
    this.intersectionPolygon,
  });

  factory ForestData.fromJson(Map<String, dynamic> json) {
    List<LatLng> parsePoints(List<dynamic> points) {
      return points.map((p) {
        if (p is List && p.length >= 2) {
          return LatLng(p[1].toDouble(), p[0].toDouble());
        } else {
          throw FormatException('Invalid point format: $p');
        }
      }).toList();
    }

    return ForestData(
      forestType: json['name']?.toString() ?? 'Không rõ tên',
      area: (json['area_ha'] ?? 0).toDouble(),
      intersectionArea: (json['intersection_area_ha'] ?? 0).toDouble(),
      polygonPoints: parsePoints(json['polygon']),
      intersectionPolygon: json.containsKey('intersection_polygon')
          ? parsePoints(json['intersection_polygon'])
          : null,
      isIntersecting: json['intersection_area_ha'] != null &&
          (json['intersection_area_ha'] as num) > 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': forestType,
      'area_ha': area,
      'intersection_area_ha': intersectionArea,
      'polygon': polygonPoints.map((p) => [p.longitude, p.latitude]).toList(),
      if (intersectionPolygon != null)
        'intersection_polygon':
            intersectionPolygon!.map((p) => [p.longitude, p.latitude]).toList(),
    };
  }
}
