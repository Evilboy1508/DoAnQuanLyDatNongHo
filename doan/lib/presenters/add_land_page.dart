import 'package:doan/models/photo_location.dart';
import 'package:doan/presenters/camera_capture_page.dart';
import 'package:doan/presenters/map_view.dart';
import 'package:doan/presenters/photo_list_page.dart';
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';

class AddLandPage extends StatefulWidget {
  const AddLandPage({
    super.key,
    required TabController tabController,
    required void Function() onSubmit,
    required String userId,
    required String userEmail,
  });

  @override
  State<AddLandPage> createState() => _AddLandPageState();
}

class _AddLandPageState extends State<AddLandPage> {
  DateTime? startDate;
  DateTime? endDate;
  final TextEditingController locationController =
      TextEditingController(); // 👈 Cho người dùng nhập

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  Widget _buildDateField({
    required String label,
    required IconData icon,
    DateTime? date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.green.shade100.withOpacity(0.4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.black54),
                const SizedBox(width: 10),
                Text(
                  date != null
                      ? DateFormat('dd/MM/yyyy').format(date)
                      : 'Chọn ngày',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Material(
          type: MaterialType.transparency, // Chặn Hero mặc định
          child: Text("Thêm mới", style: TextStyle(color: Colors.black)),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateField(
              label: "Thời gian canh tác",
              icon: Icons.calendar_today,
              date: startDate,
              onTap: () => _selectDate(context, true),
            ),
            _buildDateField(
              label: "Thời gian kết thúc",
              icon: Icons.nightlight_round,
              date: endDate,
              onTap: () => _selectDate(context, false),
            ),

            const Text(
              "Vùng canh tác",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            TextFormField(
              controller: locationController,
              decoration: InputDecoration(
                hintText: 'Nhập vị trí vùng canh tác',
                prefixIcon: const Icon(Icons.location_on),
                filled: true,
                // ignore: deprecated_member_use
                fillColor: Colors.green.shade100.withOpacity(0.4),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMapOrCameraButton(
                  icon: Icons.map,
                  label: "Chọn từ bản đồ",
                  onTap: () {
                    final regionName = locationController.text.trim();
                    if (regionName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng nhập tên vùng canh tác'),
                        ),
                      );
                      return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MapViewPage(
                          selectedRegionName: regionName,
                          capturedPoints: [], // ✅ Truyền tên vùng chính xác
                        ),
                      ),
                    );
                  },
                ),

                _buildMapOrCameraButton(
                  icon: Icons.photo_camera,
                  label: "Chụp ảnh",
                  onTap: () async {
                    final regionName = locationController.text.trim();
                    if (regionName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Vui lòng nhập tên vùng canh tác'),
                        ),
                      );
                      return;
                    }

                    final photoLocation = await Navigator.push<PhotoLocation>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CameraCapturePage(),
                      ),
                    );

                    if (photoLocation != null) {
                      // Hiện thông báo chụp ảnh thành công
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chụp ảnh thành công!')),
                      );

                      // Chuyển sang trang danh sách ảnh với ảnh mới chụp và truyền tên vùng
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PhotoListPage(
                            initialPhoto: photoLocation,
                            regionName: regionName, // Truyền tên vùng canh tác
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Không có ảnh được chụp')),
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapOrCameraButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Color(0xFF8B9A47),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}
