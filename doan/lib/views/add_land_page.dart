import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:doan/services/land_service.dart';

class AddLandPage extends StatefulWidget {
  final String userId;
  final String userEmail;
  final Function onSubmit;
  final TabController tabController;

  const AddLandPage({
    super.key,
    required this.userId,
    required this.userEmail,
    required this.onSubmit,
    required this.tabController,
  });

  @override
  State<AddLandPage> createState() => _AddLandPageState();
}

class _AddLandPageState extends State<AddLandPage> {
  List<LatLng> drawnPolygon = [];
  String regionName = '';
  String location = '';
  String cultivationTime = '';
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();
  String backgroundImage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm vùng canh tác')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 300,
              child: FlutterMap(
                options: MapOptions(
                  center: const LatLng(20.8, 106.9),
                  zoom: 14,
                  onTap: (_, latlng) {
                    setState(() {
                      drawnPolygon.add(latlng);
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: 'com.example.agritrace',
                  ),
                  PolygonLayer(
                    polygons: [
                      if (drawnPolygon.isNotEmpty)
                        Polygon(
                          points: drawnPolygon,
                          color: Colors.yellow.withOpacity(0.4),
                          borderColor: Colors.blue,
                          borderStrokeWidth: 2,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Tên vùng'),
                    onChanged: (value) => regionName = value,
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Địa điểm'),
                    onChanged: (value) => location = value,
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Thời gian canh tác'),
                    onChanged: (value) => cultivationTime = value,
                  ),
                  ListTile(
                    title: const Text('Ngày bắt đầu'),
                    subtitle: Text("${startDate.toLocal()}".split(' ')[0]),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: startDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setState(() => startDate = picked);
                      },
                    ),
                  ),
                  ListTile(
                    title: const Text('Ngày kết thúc'),
                    subtitle: Text("${endDate.toLocal()}".split(' ')[0]),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: endDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setState(() => endDate = picked);
                      },
                    ),
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Hình nền (URL)'),
                    onChanged: (value) => backgroundImage = value,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: drawnPolygon.length >= 3
                        ? () async {
                            try {
                              await LandService.submitLand(
                                
                                userId: widget.userId,
                                userEmail: widget.userEmail,
                                regionName: regionName,
                                location: location,
                                area: 0.0, // Thay bằng giá trị tính toán diện tích
                                polygonPoints: drawnPolygon.map((p) => [p.latitude, p.longitude]).toList(),
                                cultivationTime: cultivationTime,
                                startDate: startDate,
                                endDate: endDate,
                                backgroundImage: backgroundImage, status: '', name: '',
                              );
                              widget.onSubmit();
                              Navigator.pop(context, true);
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Lỗi: $e')),
                              );
                            }
                          }
                        : null,
                    child: const Text('Gửi yêu cầu'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}