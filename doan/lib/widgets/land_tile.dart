import 'package:flutter/material.dart';
import 'package:doan/models/land_model.dart';
import 'package:doan/views/land_detail_page.dart'; // Import trang chi tiết

class LandTile extends StatelessWidget {
  final LandModel land;

  const LandTile({super.key, required this.land});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: const Icon(Icons.landscape, color: Color(0xFF8A9A3F), size: 40),
        title: Text(
          land.name ?? 'Unnamed Land',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: Color(0xFF4A704F),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              'Diện tích: ${land.area} ha',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Trạng thái: ${land.status == 'approved' ? 'Đã duyệt' : 'Chờ phê duyệt'}',
              style: TextStyle(
                fontSize: 14,
                color: land.status == 'approved' ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LandDetailPage(land: land),
            ),
          );
        },
      ),
    );
  }
}