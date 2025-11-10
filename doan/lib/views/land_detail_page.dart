import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/land_model.dart';

class LandDetailPage extends StatefulWidget {
  final LandModel land;
  const LandDetailPage({super.key, required this.land});

  @override
  _LandDetailPageState createState() => _LandDetailPageState();
}

class _LandDetailPageState extends State<LandDetailPage> {
  List<LatLng> landPolygon = [];
  List<LatLng> intersectionPolygon = [];
  List<LatLng> forestPolygons = [];
  double intersectionArea = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchLandDetail();
  }

  Future<void> _fetchLandDetail() async {
    final response = await http.get(Uri.parse(
        'http://localhost:3000/api/lands/detail/${widget.land.id}'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      print("API Response: $data"); // Debug: Kiểm tra dữ liệu trả về
      setState(() {
        landPolygon = (jsonDecode(data['polygon_points']) as List)
            .map((point) => LatLng(point[1], point[0]))
            .toList();
        intersectionPolygon = data['intersectionPolygon'] != null
            ? (jsonDecode(data['intersectionPolygon']) as List)
                .map((point) => LatLng(point[1], point[0]))
                .toList()
            : [];
        forestPolygons = (data['forestPolygons'] as List?)
                ?.map((poly) => jsonDecode(poly) as List)
                .expand((poly) => poly.map((point) => LatLng(point[1], point[0])))
                .toList() ??
            [];
        intersectionArea = (data['intersection_area'] as num?)?.toDouble() ?? 0.0;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi tải chi tiết vùng đất: ${response.statusCode}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chi tiết vùng đất',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 300,
            child: FlutterMap(
              options: MapOptions(
                center: landPolygon.isNotEmpty
                    ? landPolygon.first
                    : const LatLng(20.843, 106.958),
                zoom: 14,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.agritrace',
                ),
                PolygonLayer(
                  polygons: [
                    if (landPolygon.isNotEmpty)
                      Polygon(
                        points: landPolygon,
                        color: Colors.yellow.withOpacity(0.4),
                        borderColor: Colors.blue,
                        borderStrokeWidth: 2,
                      ),
                    if (intersectionPolygon.isNotEmpty)
                      Polygon(
                        points: intersectionPolygon,
                        color: const Color.fromRGBO(255, 0, 0, 0.5), // Giống MapViewPage: vùng giao cắt
                        borderColor: Colors.red,
                        borderStrokeWidth: 2,
                      ),
                    if (forestPolygons.isNotEmpty)
                      Polygon(
                        points: forestPolygons,
                        color: Colors.green.withOpacity(0.4),
                        borderColor: Colors.green,
                        borderStrokeWidth: 2,
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoCard(
                    icon: Icons.location_on,
                    label: "Địa điểm",
                    value: widget.land.name ?? 'Không rõ',
                  ),
                  _buildInfoCard(
                    icon: Icons.square_foot,
                    label: "Diện tích",
                    value: '${widget.land.area.toStringAsFixed(2)} ha',
                  ),
                  if (widget.land.intersectionArea != null)
                    _buildInfoCard(
                      icon: Icons.compare_arrows,
                      label: "Diện tích giao cắt",
                      value: '${intersectionArea.toStringAsFixed(2)} ha',
                    ),
                  if (widget.land.forestType?.isNotEmpty == true)
                    _buildInfoCard(
                      icon: Icons.forest,
                      label: "Loại rừng",
                      value: widget.land.forestType!,
                    ),
                  _buildInfoCard(
                    icon: widget.land.status == 'approved'
                        ? Icons.check_circle
                        : Icons.access_time,
                    label: "Trạng thái",
                    value: widget.land.status == 'approved'
                        ? "Đã duyệt"
                        : "Chờ phê duyệt",
                    valueColor: widget.land.status == 'approved'
                        ? Colors.green
                        : Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "📍 Tọa độ ranh giới:",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: landPolygon.map((point) {
                          return Text(
                            '• ${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
                            style: const TextStyle(fontSize: 14),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 28),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          value,
          style: TextStyle(
            fontSize: 15,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ),
    );
  }
}