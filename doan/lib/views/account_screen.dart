import 'package:doan/views/login_page.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'package:doan/views/home_screen.dart';
import 'package:doan/views/land_screen.dart';
import 'edit_account_page.dart';
import 'package:doan/services/land_service.dart'; // Thêm import

class AccountPage extends StatefulWidget {
  final UserModel user;

  const AccountPage({super.key, required this.user});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late UserModel _currentUser;

  // Loại bỏ get approvedLands => [], sử dụng từ LandService
  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    // Tùy chọn: Gọi fetchLands để cập nhật dữ liệu
    // LandService.fetchLands().then((_) {
    //   if (mounted) setState(() {});
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 30),

            // Avatar + Name
            CircleAvatar(
              radius: 40,
              backgroundColor: const Color(0xFF8A9A3F),
              child: Text(
                _currentUser.name.isNotEmpty
                    ? _currentUser.name[0].toUpperCase()
                    : "?",
                style: const TextStyle(fontSize: 32, color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _currentUser.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),

            // User Info Card
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow("👤 Tên người dùng:", _currentUser.name),
                      const SizedBox(height: 10),
                      _buildRow("📧 Email:", _currentUser.email),
                      const SizedBox(height: 10),
                      _buildRow("🆔 Mã người dùng:", _currentUser.id),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Button: Edit Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: () async {
                  final updatedUser = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditAccountPage(
                        userId: _currentUser.id,
                        user: _currentUser,
                      ),
                    ),
                  );

                  if (updatedUser != null && mounted) {
                    setState(() {
                      _currentUser = updatedUser;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8A9A3F),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text("Sửa thông tin tài khoản"),
              ),
            ),

            const SizedBox(height: 16),

            // Button: Logout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LoginPage(email: ''),
                    ),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout),
                label: const Text("Đăng xuất"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: const Color(0xFF8A9A3F),
        unselectedItemColor: Colors.grey,
        onTap: (index) async {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => HomeScreen(approvedLands: LandService.approvedLands),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => LandScreen(
                  approvedLands: LandService.approvedLands,
                  pendingLands: LandService.pendingLands,
                ),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Vùng canh tác',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Tài khoản'),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(flex: 6, child: Text(value)),
      ],
    );
  }
}