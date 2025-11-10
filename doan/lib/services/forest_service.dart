import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

class ForestService {
  static Future<List<List<LatLng>>> loadForestPolygons() async {
    final List<List<LatLng>> polygons = [];

    final List<String> files = [
      'assets/data/protectedplanet_data_areas_page1.json',
      'assets/data/protectedplanet_data_areas_page2.json',
      'assets/data/protectedplanet_data_areas_page3.json',
      'assets/data/protectedplanet_data_areas_page4.json',
      'assets/data/protectedplanet_data_areas_page5.json',
      // Thêm dòng này nếu có file test riêng
      'assets/data/forest_data.json',
    ];

    for (final file in files) {
      try {
        final jsonString = await rootBundle.loadString(file);
        final decoded = jsonDecode(jsonString);

        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('areas') && decoded['areas'] is List) {
            final List<dynamic> areas = decoded['areas'];
            for (final area in areas) {
              final polygonCoords = area['polygon'];
              if (polygonCoords is List) {
                final polygon = polygonCoords.map<LatLng>((c) {
                  return LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble());
                }).toList();

                if (polygon.isNotEmpty && polygon.first != polygon.last) {
                  polygon.add(polygon.first); // đóng kín
                }

                if (polygon.length >= 4) {
                  polygons.add(polygon);
                }
              }
            }
            print('✅ Đã load ${areas.length} vùng từ file $file');
          } else if (decoded.containsKey('protected_areas') && decoded['protected_areas'] is List) {
            final List<dynamic> protectedAreas = decoded['protected_areas'];

            for (final area in protectedAreas) {
              final geojson = area['geojson'];
              final geometry = geojson?['geometry'];
              final type = geometry?['type'];

              if (type == 'Polygon') {
                final List coords = geometry['coordinates'][0];
                final polygon = coords.map<LatLng>((c) {
                  return LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble());
                }).toList();

                if (polygon.isNotEmpty && polygon.first != polygon.last) {
                  polygon.add(polygon.first);
                }

                if (polygon.length >= 4) {
                  polygons.add(polygon);
                }
              } else if (type == 'MultiPolygon') {
                final List multiCoords = geometry['coordinates'];
                for (final coords in multiCoords) {
                  final List ring = coords[0];
                  final polygon = ring.map<LatLng>((c) {
                    return LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble());
                  }).toList();

                  if (polygon.isNotEmpty && polygon.first != polygon.last) {
                    polygon.add(polygon.first);
                  }

                  if (polygon.length >= 4) {
                    polygons.add(polygon);
                  }
                }
              }
            }

            print('✅ Đã load ${protectedAreas.length} vùng từ file $file');
          } else {
            print('❌ File $file không có "areas" hoặc "protected_areas" hợp lệ');
          }
        } else {
          print('❌ File $file không phải Map<String, dynamic>. Root: ${decoded.runtimeType}');
        }
      } catch (e) {
        print('❌ Lỗi đọc file $file: $e');
      }
    }

    print('✅ Tổng số vùng rừng đã load: ${polygons.length}');
    return polygons;
  }
}
