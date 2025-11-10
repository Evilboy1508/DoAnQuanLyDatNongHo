import 'package:latlong2/latlong.dart';

class LandRequest {
  final double area;
  final double intersectionArea;
  final String? forestType;
  final List<LatLng> polygonPoints;

  LandRequest({
    required this.area,
    required this.intersectionArea,
    this.forestType,
    required this.polygonPoints,
  });
}
