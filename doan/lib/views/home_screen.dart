import 'package:doan/models/land_model.dart';
import 'package:doan/utils/user_storage.dart';
import 'package:doan/views/home_detail_page.dart';
import 'package:doan/services/user_service.dart'; // Giả định
import 'package:doan/views/land_screen.dart';
import 'package:doan/views/account_screen.dart';
import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriTrace',
      theme: ThemeData(fontFamily: 'Roboto', primarySwatch: Colors.green),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final List<LandModel> approvedLands;

  const HomeScreen({super.key, this.approvedLands = const []});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff8f8f8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              const Text(
                "Chào, AgriTrace!",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.green, size: 18),
                  Text(
                    " Krông Pắk , Đắk Lắk",
                    style: TextStyle(color: Colors.green),
                  ),
                ],
              ),
              TextField(
                decoration: InputDecoration(
                  hintText: "Tìm kiếm vùng canh tác tại đây...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.green.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ...approvedLands.map(
                (region) => GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomeDetailPage(land: region),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: AssetImage(
                          region.backgroundImage ?? 'assets/map.png',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                    height: 140,
                    padding: const EdgeInsets.all(12),
                    alignment: Alignment.bottomLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          region.name ?? 'Không rõ',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              region.cultivationTime ?? 'Không rõ',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF8A9A3F),
        unselectedItemColor: Colors.grey,
        onTap: (index) async {
  if (index == 1) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LandScreen(approvedLands: approvedLands, pendingLands: []),
      ),
    );
  } else if (index == 2) {
    // 🔹 Lấy email người dùng đã đăng nhập
    final currentEmail = await UserStorage.getCurrentUserEmail();

    if (currentEmail != null && currentEmail.isNotEmpty) {
      final user = await UserService().getUserByEmail(currentEmail);

      if (user != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AccountPage(user: user)),
        );
      } else {
        print("❌ Không tìm thấy user trong database với email: $currentEmail");
      }
    } 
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
}
