import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:doan/views/land_screen.dart';
import 'package:doan/services/land_service.dart';
import 'package:doan/utils/user_storage.dart';
import 'package:doan/services/user_service.dart';

class LandSummaryPage extends StatelessWidget {
  final double area;
  final double? intersectionArea;
  final String? forestType;
  final List<LatLng> polygonPoints;
  final List<List<LatLng>> intersectionPolygons;
  final void Function()? onSubmit;
  final TabController? tabController;
  final String regionName;
  final int forestCount;

  const LandSummaryPage({
    super.key,
    required this.area,
    this.intersectionArea,
    this.forestType,
    required this.polygonPoints,
    required this.intersectionPolygons,
    this.onSubmit,
    this.tabController,
    required this.regionName,
    required this.forestCount,
  });

  LatLng _calculateCenter() {
    if (polygonPoints.isEmpty) return const LatLng(20.843, 106.958); // Hà Nội mặc định
    double lat = 0, lon = 0;
    for (var point in polygonPoints) {
      lat += point.latitude;
      lon += point.longitude;
    }
    return LatLng(lat / polygonPoints.length, lon / polygonPoints.length);
  }

  Future<void> _submitToServer(BuildContext context) async {
    try {
      final currentEmail = await UserStorage.getCurrentUserEmail();
      if (currentEmail == null || currentEmail.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⚠️ Chưa đăng nhập!')),
          );
        }
        return;
      }

      final user = await UserService().getUserByEmail(currentEmail);
      if (user == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Không tìm thấy user với email: $currentEmail')),
          );
        }
        return;
      }

      final center = _calculateCenter();
      print('📡 Dữ liệu gửi lên: name=$regionName, userId=${user.id}, location=$center, area=$area, polygonPoints=$polygonPoints');

      await LandService.submitLand(
        name: regionName,
        userId: user.id.toString(),
        userEmail: user.email,
        regionName: regionName,
        location: '${center.latitude},${center.longitude}',
        area: area,
        polygonPoints: polygonPoints.map((p) => [p.latitude, p.longitude]).toList(),
        intersectionArea: intersectionArea,
        forestType: forestType,
        cultivationTime: '',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
        backgroundImage: '',
        forestCount: forestCount,
        status: 'pending',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Đã gửi yêu cầu phê duyệt')),
        );

        await Future.delayed(const Duration(seconds: 1));
        await LandService.fetchLands();
        final approvedLands = LandService.approvedLands;
        final pendingLands = LandService.pendingLands;

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => LandScreen(
                approvedLands: approvedLands,
                pendingLands: pendingLands,
                initialTabIndex: 1,
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Gửi thất bại: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = _calculateCenter();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Tình trạng vùng canh tác'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(center: center, zoom: 14),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.agritrace',
              ),
              if (polygonPoints.isNotEmpty)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: polygonPoints,
                      color: Colors.yellow.withOpacity(0.4),
                      borderColor: Colors.red,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              if (intersectionPolygons.isNotEmpty)
                PolygonLayer(
                  polygons: intersectionPolygons.map((polygon) {
                    return Polygon(
                      points: polygon,
                      color: Colors.orange.withOpacity(0.4),
                      borderColor: Colors.orange,
                      borderStrokeWidth: 1.5,
                    );
                  }).toList(),
                ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInfoField(icon: Icons.map, label: '${area.toStringAsFixed(2)} ha'),
                const SizedBox(height: 12),
                _buildInfoField(
                  icon: Icons.layers,
                  label: intersectionArea != null
                      ? '${intersectionArea!.toStringAsFixed(2)} ha'
                      : 'Không giao cắt',
                ),
                const SizedBox(height: 12),
                _buildInfoField(icon: Icons.forest, label: forestType ?? 'Không có'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => _submitToServer(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8EB255),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Gửi yêu cầu phê duyệt', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[700]),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}