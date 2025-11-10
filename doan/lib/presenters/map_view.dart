import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:doan/services/forest_service.dart';
import 'package:turf/turf.dart' as turf;
import 'package:doan/views/land_summary_page.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class MapViewPage extends StatefulWidget {
  const MapViewPage({
    super.key,
    required this.selectedRegionName,
    required this.capturedPoints,
  });

  final String selectedRegionName;
  final List<LatLng> capturedPoints;

  @override
  State<MapViewPage> createState() => _MapViewPageState();
}

class _MapViewPageState extends State<MapViewPage> {
  final MapController _mapController = MapController();
  InAppWebViewController? webViewController;
  List<LatLng> drawnPolygon = [];
  bool isDrawing = false;
  List<List<LatLng>> forestPolygons = [];
  List<List<LatLng>> intersectionPolygons = [];
  Set<int> intersectingForestIndexes = {};
  bool hasIntersection = false;
  double intersectionArea = 0.0;

  @override
  void initState() {
    super.initState();
    _loadForestData();

    if (widget.capturedPoints.length >= 3) {
      drawnPolygon = convexHull(widget.capturedPoints);

      // Gọi kiểm tra giao cắt sau khi build xong
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAndStoreIntersections();
      });
    }
  }

  List<LatLng> convexHull(List<LatLng> points) {
    if (points.length < 3) return points;

    List<LatLng> sortedPoints = List.from(points);
    sortedPoints.sort((a, b) {
      if (a.longitude == b.longitude) {
        return a.latitude.compareTo(b.latitude);
      }
      return a.longitude.compareTo(b.longitude);
    });

    List<LatLng> lower = [];
    for (var p in sortedPoints) {
      while (lower.length >= 2 &&
          cross(lower[lower.length - 2], lower.last, p) <= 0) {
        lower.removeLast();
      }
      lower.add(p);
    }

    List<LatLng> upper = [];
    for (var p in sortedPoints.reversed) {
      while (upper.length >= 2 &&
          cross(upper[upper.length - 2], upper.last, p) <= 0) {
        upper.removeLast();
      }
      upper.add(p);
    }

    lower.removeLast();
    upper.removeLast();

    return lower + upper;
  }

  double cross(LatLng o, LatLng a, LatLng b) {
    return (a.longitude - o.longitude) * (b.latitude - o.latitude) -
        (a.latitude - o.latitude) * (b.longitude - o.longitude);
  }

  Future<void> _loadForestData() async {
    final data = await ForestService.loadForestPolygons();
    setState(() {
      forestPolygons = data;
    });
  }

  List<turf.Position> _toClosedTurfPositions(List<LatLng> polygon) {
    final positions = polygon
        .map((p) => turf.Position(p.longitude, p.latitude))
        .toList();
    if (positions.isNotEmpty && positions.first != positions.last) {
      positions.add(positions.first);
    }
    return positions;
  }

  void _zoomIn() =>
      _mapController.move(_mapController.center, _mapController.zoom + 1);
  void _zoomOut() =>
      _mapController.move(_mapController.center, _mapController.zoom - 1);

  void _startDrawPolygon() {
    setState(() {
      drawnPolygon.clear();
      isDrawing = true;
      intersectionPolygons.clear();
      intersectingForestIndexes.clear();
      intersectionArea = 0.0;
      hasIntersection = false;
    });
  }

  void _clearPolygon() {
    setState(() {
      drawnPolygon.clear();
      isDrawing = false;
      intersectionPolygons.clear();
      intersectingForestIndexes.clear();
      intersectionArea = 0.0;
      hasIntersection = false;
    });
  }

  void _onMapTap(TapPosition tapPosition, LatLng latlng) {
    if (isDrawing && drawnPolygon.length < 6) {
      setState(() {
        drawnPolygon.add(latlng);
      });

      if (drawnPolygon.length >= 3) {
        _checkAndStoreIntersections();
        // ignore: unused_local_variable
        final area = _calculateArea(drawnPolygon);

        // ScaffoldMessenger.of(context).showSnackBar(
          // SnackBar(
            // content: Text(
            //   'Diện tích vùng: ${area.toStringAsFixed(2)} ha\n'
            //   '${hasIntersection ? "Có giao cắt với đất rừng\nDiện tích vùng rừng giao cắt: ${intersectionArea.toStringAsFixed(2)} ha" : "Không giao cắt"}',
            // ),
        //   ),
        // );
      }
    }
  }

  double _calculateArea(List<LatLng> polygon) {
    final coordinates = _toClosedTurfPositions(polygon);
    final turfPolygon = turf.Polygon(coordinates: [coordinates]);
    final area = turf.area(turfPolygon);
    return area! / 10_000; // m² -> ha
  }

  Future<void> _checkAndStoreIntersections() async {
    intersectionPolygons.clear();
    intersectionArea = 0.0;
    hasIntersection = false;
    intersectingForestIndexes.clear();

    if (drawnPolygon.length < 3 || webViewController == null) return;

    final drawnGeoJson = _toGeoJsonPolygon(drawnPolygon);
    final forestGeoJsons = forestPolygons.asMap().entries.map((entry) {
      final index = entry.key;
      final polygon = entry.value;
      return {'index': index, 'geoJson': _toGeoJsonPolygon(polygon)};
    }).toList();

    final result = await webViewController!.evaluateJavascript(
      source:
          '''
      (function() {
        var drawnTurf = turf.polygon(${jsonEncode(drawnGeoJson['geometry']['coordinates'])});
        var intersections = [];
        var totalArea = 0.0;
        ${jsonEncode(forestGeoJsons)}.forEach(function(forest) {
          var forestTurf = turf.polygon(forest.geoJson.geometry.coordinates);
          var intersection = turf.intersect(drawnTurf, forestTurf);
          if (intersection) {
            var area = turf.area(intersection) / 10000; // m² -> ha
            intersections.push({
              index: forest.index,
              coordinates: intersection.geometry.coordinates,
              area: area
            });
          }
        });
        return {
          hasIntersection: intersections.length > 0,
          intersections: intersections,
          totalArea: intersections.reduce((sum, i) => sum + i.area, 0.0)
        };
      })();
    ''',
    );

    if (result != null) {
      setState(() {
        hasIntersection = result['hasIntersection'] ?? false;
        intersectionArea = (result['totalArea'] ?? 0.0).toDouble();
        for (var intersection in result['intersections'] ?? []) {
          final index = intersection['index'] as int;
          final coordinates = intersection['coordinates'][0] as List<dynamic>;
          final intersectionPoints = coordinates
              .map((pos) => LatLng(pos[1], pos[0]))
              .toList();
          if (intersectionPoints.length >= 3) {
            intersectionPolygons.add(intersectionPoints);
            intersectingForestIndexes.add(index);
          }
        }
      });
    }
  }

  /// Hàm mới bạn cần để tính giao cắt cho điểm chụp ảnh (capturedPoints)
  Future<Map<String, dynamic>?> calculateIntersectionForCapturedPoints() async {
    if (widget.capturedPoints.length < 3 || webViewController == null) return null;

    final capturedGeoJson = _toGeoJsonPolygon(widget.capturedPoints);
    final forestGeoJsons = forestPolygons.map(_toGeoJsonPolygon).toList();

    final result = await webViewController!.evaluateJavascript(
      source: '''
      (function() {
        var drawnTurf = turf.polygon(${jsonEncode(capturedGeoJson['geometry']['coordinates'])});
        var intersections = [];
        var totalArea = 0.0;
        ${jsonEncode(forestGeoJsons)}.forEach(function(forest) {
          var forestTurf = turf.polygon(forest.geometry.coordinates);
          var intersection = turf.intersect(drawnTurf, forestTurf);
          if (intersection) {
            var area = turf.area(intersection) / 10000; // m² -> ha
            intersections.push({
              coordinates: intersection.geometry.coordinates,
              area: area
            });
          }
        });
        return {
          hasIntersection: intersections.length > 0,
          intersections: intersections,
          totalArea: intersections.reduce((sum, i) => sum + i.area, 0.0)
        };
      })();
      ''',
    );

    if (result == null) return null;

    return {
      'hasIntersection': result['hasIntersection'] ?? false,
      'totalArea': (result['totalArea'] ?? 0.0).toDouble(),
      'intersections': (result['intersections'] as List<dynamic>).map((intersection) {
        final coords = intersection['coordinates'][0] as List<dynamic>;
        final points = coords.map((pos) => LatLng(pos[1], pos[0])).toList();
        return points;
      }).toList(),
    };
  }

  void _showIntersectionInWebView() async {
    if (webViewController != null && drawnPolygon.isNotEmpty) {
      final drawnGeoJson = _toGeoJsonPolygon(drawnPolygon);
      final forestGeoJsons = forestPolygons.map(_toGeoJsonPolygon).toList();
      await webViewController!.evaluateJavascript(
        source:
            '''
        window.drawPolygons(${jsonEncode(drawnGeoJson)}, ${jsonEncode(forestGeoJsons)});
      ''',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.capturedPoints.isNotEmpty
        ? widget.capturedPoints.first
        : LatLng(20.843, 106.958);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tình trạng vùng canh tác'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(center: center, zoom: 11.5, onTap: _onMapTap),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.doan',
              ),
              PolygonLayer(
                polygons: List.generate(forestPolygons.length, (index) {
                  final polygon = forestPolygons[index];
                  return Polygon(
                    points: polygon,
                    color: Colors.green.withOpacity(0.4),
                    borderColor: intersectingForestIndexes.contains(index)
                        ? Colors.red
                        : Colors.green,
                    borderStrokeWidth: 1.5,
                    isFilled: true,
                  );
                }),
              ),
              if (drawnPolygon.isNotEmpty)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: drawnPolygon,
                      color: Colors.yellow.withOpacity(0.4),
                      borderColor: Colors.blue,
                      borderStrokeWidth: 2,
                      isFilled: true,
                    ),
                  ],
                ),
              if (hasIntersection && intersectionPolygons.isNotEmpty)
                PolygonLayer(
                  polygons: intersectionPolygons
                      .map(
                        (polygon) => Polygon(
                          points: polygon,
                          color: const Color.fromRGBO(255, 0, 0, 0.5),
                          borderColor: Colors.red,
                          borderStrokeWidth: 1.5,
                          isFilled: true,
                        ),
                      )
                      .toList(),
                ),
              MarkerLayer(
                markers: widget.capturedPoints
                    .map(
                      (point) => Marker(
                        point: point,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.orange,
                          size: 30,
                        ),
                      ),
                    )
                    .toList(),
              ),
              MarkerLayer(
                markers: drawnPolygon
                    .map(
                      (point) => Marker(
                        point: point,
                        width: 8,
                        height: 8,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          // WebView for calculations (hidden, used for processing)
          Positioned(
            width: 0,
            height: 0,
            child: InAppWebView(
              initialFile: 'assets/turf_intersection.html',
              onWebViewCreated: (controller) {
                webViewController = controller;
              },
              onLoadStop: (controller, url) {
                _showIntersectionInWebView();
              },
            ),
          ),
          Positioned(
            right: 10,
            top: 20,
            child: Column(
              children: [
                _buildControlButton(icon: Icons.add, onPressed: _zoomIn),
                _buildControlButton(icon: Icons.remove, onPressed: _zoomOut),
                const SizedBox(height: 10),
                _buildControlButton(
                  icon: Icons.pentagon,
                  onPressed: _startDrawPolygon,
                ),
                _buildControlButton(
                  icon: Icons.delete,
                  onPressed: _clearPolygon,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(10.0),
        child: ElevatedButton.icon(
          onPressed: drawnPolygon.length >= 3
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LandSummaryPage(
                        area: _calculateArea(drawnPolygon),
                        intersectionArea: hasIntersection
                            ? intersectionArea
                            : null,
                        forestType: hasIntersection
                            ? "Đất rừng phòng hộ"
                            : null,
                        polygonPoints: drawnPolygon,
                        intersectionPolygons: intersectionPolygons,
                        regionName: widget.selectedRegionName,
                        forestCount: intersectingForestIndexes.length,
                      ),
                    ),
                  );
                }
              : null,
          icon: const Icon(Icons.save),
          label: const Text('Lưu & Xem kết quả'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: FloatingActionButton(
        mini: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        onPressed: onPressed,
        child: Icon(icon),
      ),
    );
  }

  Map<String, dynamic> _toGeoJsonPolygon(List<LatLng> points) {
    final coordinates = points.map((p) => [p.longitude, p.latitude]).toList();
    if (coordinates.first[0] != coordinates.last[0] ||
        coordinates.first[1] != coordinates.last[1]) {
      coordinates.add(coordinates.first);
    }
    return {
      "type": "Feature",
      "geometry": {
        "type": "Polygon",
        "coordinates": [coordinates],
      },
      "properties": {},
    };
  }
}
