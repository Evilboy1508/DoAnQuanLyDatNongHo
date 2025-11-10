import 'dart:io';
import 'package:doan/models/photo_location.dart';
import 'package:doan/presenters/camera_capture_page.dart';
import 'package:doan/presenters/map_view.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PhotoListPage extends StatefulWidget {
  final PhotoLocation? initialPhoto;
  final String? regionName;

  const PhotoListPage({
    super.key,
    this.initialPhoto,
    this.regionName,
  });

  @override
  State<PhotoListPage> createState() => _PhotoListPageState();
}

class _PhotoListPageState extends State<PhotoListPage> {
  final List<PhotoLocation> photoLocations = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialPhoto != null && widget.initialPhoto!.image.existsSync()) {
      photoLocations.add(widget.initialPhoto!);
    }
  }

  Future<void> _captureNewPhoto() async {
    final result = await Navigator.push<PhotoLocation>(
      context,
      MaterialPageRoute(builder: (_) => const CameraCapturePage()),
    );

    if (result != null && await result.image.exists()) {
      setState(() {
        photoLocations.add(result);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chụp ảnh thành công!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không có ảnh được chụp')),
      );
    }
  }

  Future<void> _submitApprovalRequest() async {
    if (photoLocations.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cần ít nhất 3 tọa độ để gửi yêu cầu phê duyệt.'),
        ),
      );
      return;
    }

    try {
      final url = Uri.parse('http://10.0.2.2:3001/land-requests');
      final polygonPoints = photoLocations.map((pl) => [pl.latitude, pl.longitude]).toList();

      final requestBody = {
        'name': widget.regionName ?? 'Vùng canh tác mặc định',
        'user_id': '49c945e6-2fee-4dc5-9bd1-732b50f66dfb',
        'area': 0.0,
        'polygon_points': jsonEncode(polygonPoints),
        'status': 'pending',
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gửi yêu cầu phê duyệt thành công!')),
        );
        setState(() {
          photoLocations.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gửi yêu cầu thất bại: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi: $e')),
      );
    }
  }

  void _showLandStatus() {
    if (photoLocations.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cần ít nhất 3 tọa độ để xem tình trạng vùng canh tác.'),
        ),
      );
      return;
    }

    final capturedPoints = photoLocations.map((pl) => LatLng(pl.latitude, pl.longitude)).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapViewPage(
          selectedRegionName: widget.regionName ?? "Vùng canh tác",
          capturedPoints: capturedPoints,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách tọa độ đã chụp')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _captureNewPhoto,
                  child: const Text('Chụp ảnh mới'),
                ),
                ElevatedButton(
                  onPressed: photoLocations.length >= 3 ? _submitApprovalRequest : null,
                  child: const Text('Gửi yêu cầu phê duyệt'),
                ),
              ],
            ),
          ),
          if (photoLocations.length >= 3)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton(
                onPressed: _showLandStatus,
                child: const Text('Tình trạng vùng canh tác'),
              ),
            ),
          Expanded(
            child: photoLocations.isEmpty
                ? const Center(child: Text('Chưa có tọa độ nào được chụp.'))
                : ListView.builder(
                    itemCount: photoLocations.length,
                    itemBuilder: (context, index) {
                      final photo = photoLocations[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        child: ListTile(
                          leading: photo.image.existsSync()
                              ? Image.file(
                                  File(photo.image.path),
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.broken_image, color: Colors.red),
                          title: Text('Tọa độ ${index + 1}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Vị trí: ${photo.latitude.toStringAsFixed(6)}, ${photo.longitude.toStringAsFixed(6)}'),
                              Text('Thời gian: ${photo.timestamp.toIso8601String().split('T')[0]} ${photo.timestamp.toIso8601String().split('T')[1].split('.')[0]}'),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            tooltip: 'Xóa tọa độ',
                            onPressed: () {
                              setState(() {
                                photoLocations.removeAt(index);
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Đã xóa tọa độ thứ ${index + 1}')),
                              );
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MapViewPage(
                                  selectedRegionName: widget.regionName ?? "Vùng canh tác",
                                  capturedPoints: photoLocations.map((e) => LatLng(e.latitude, e.longitude)).toList(),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
