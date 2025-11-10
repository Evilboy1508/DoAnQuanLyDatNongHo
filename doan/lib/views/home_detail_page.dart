import 'package:flutter/material.dart';
import 'package:doan/models/land_model.dart';
import 'package:doan/services/land_service.dart';

class HomeDetailPage extends StatelessWidget {
  final LandModel land;

  const HomeDetailPage({super.key, required this.land});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailItem('Địa điểm:', land.name),
            _buildDetailItem('Diện tích:', '${(land.area).toStringAsFixed(2)} ha'),
            _buildDetailItem('Ngày bắt đầu:', _formatDate(land.startDate)),
            _buildDetailItem('Ngày kết thúc:', _formatDate(land.endDate)),
            if (land.intersectionArea != null)
              _buildDetailItem('Diện tích giao cắt:', '${land.intersectionArea!.toStringAsFixed(2)} ha'),
            if (land.forestType != null)
              _buildDetailItem('Loại rừng:', land.forestType!),
            
            const Text(
              'Tọa độ ranh giới:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            
            const SizedBox(height: 8),
            ...land.polygonPoints.map(
              (point) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '• ${point[0].toStringAsFixed(6)}, ${point[1].toStringAsFixed(6)}',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (land.status != 'approved') // Thay isApproved bằng status
              ElevatedButton(
                onPressed: () => _handleApproval(context),
                child: const Text('Phê duyệt vùng đất'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value ?? 'Không rõ', // Xử lý giá trị null
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Không rõ';
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _handleApproval(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận phê duyệt'),
        content: const Text('Bạn có chắc chắn muốn phê duyệt vùng đất này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Phê duyệt'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await LandService.approveLand(land.id); // Gửi yêu cầu phê duyệt qua API
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã phê duyệt thành công!')),
          );
          Navigator.pop(context); // Quay lại màn hình trước
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi khi phê duyệt: $e')),
          );
        }
      }
    }
  }
}