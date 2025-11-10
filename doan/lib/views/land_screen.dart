import 'package:doan/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:doan/presenters/add_land_page.dart';
import 'package:doan/views/home_screen.dart';
import 'package:doan/views/account_screen.dart';
import 'package:doan/services/land_service.dart';
import 'package:doan/widgets/land_tile.dart';
import 'package:doan/models/land_model.dart';
import 'package:doan/utils/user_storage.dart';
import 'package:doan/models/user_model.dart';

class LandScreen extends StatefulWidget {
  final int initialTabIndex;
  final List<LandModel> approvedLands;
  final List<LandModel> pendingLands;

  const LandScreen({
    super.key,
    this.initialTabIndex = 0,
    required this.approvedLands,
    required this.pendingLands,
  });

  @override
  State<LandScreen> createState() => _LandScreenState();
}

class _LandScreenState extends State<LandScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<LandModel> _approvedLands = [];
  List<LandModel> _pendingLands = [];
  bool _isLoading = false;

  UserModel? currentUser; // 🔹 Biến để lưu user hiện tại

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _loadCurrentUser();
    _loadLandData();
  }

  // 🔹 Lấy user hiện tại từ UserStorage + UserService
  Future<void> _loadCurrentUser() async {
    final email = await UserStorage.getCurrentUserEmail();
    if (email != null && email.isNotEmpty) {
      final user = await UserService().getUserByEmail(email);
      if (mounted) {
        setState(() {
          currentUser = user;
        });
      }
    }
  }

  Future<void> _loadLandData() async {
    setState(() => _isLoading = true);
    try {
      final allLands = await LandService.fetchLands();
      setState(() {
        _approvedLands = allLands.where((e) => e.status == 'approved').toList();
        _pendingLands = allLands.where((e) => e.status == 'pending').toList();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi tải dữ liệu: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void didUpdateWidget(covariant LandScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.approvedLands != oldWidget.approvedLands ||
        widget.pendingLands != oldWidget.pendingLands) {
      _loadLandData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Quản lý vùng canh tác"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Đã duyệt'),
            Tab(text: 'Chờ phê duyệt'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildLandList(_approvedLands),
                _buildLandList(_pendingLands),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          if (currentUser == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Vui lòng đăng nhập trước')),
            );
            return;
          }
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddLandPage(
                userId: currentUser!.id.toString(),
                userEmail: currentUser!.email,
                onSubmit: _loadLandData,
                tabController: _tabController,
              ),
            ),
          );
          if (result == true) {
            await _loadLandData();
            _tabController.animateTo(1);
          }
        },
        backgroundColor: const Color(0xFF8A9A3F),
        icon: Image.asset(
          'assets/icons/lacay.png',
          width: 24,
          height: 24,
          color: Colors.white,
        ),
        label: const Text(
          'Thêm mới',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        selectedItemColor: const Color(0xFF8A9A3F),
        unselectedItemColor: Colors.grey,
        onTap: (index) async {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => HomeScreen(approvedLands: _approvedLands),
              ),
            );
          } else if (index == 2) {
            final email = await UserStorage.getCurrentUserEmail();
            if (email != null && email.isNotEmpty) {
              final user = await UserService().getUserByEmail(email);
              if (user != null) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => AccountPage(user: user)),
                );
              } else {
                print(
                    "❌ Không tìm thấy user trong database với email: $email");
              }
            } else {
              print("⚠️ Chưa đăng nhập!");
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

  Widget _buildLandList(List<LandModel> lands) {
    if (lands.isEmpty) {
      return const Center(child: Text('Không có vùng canh tác nào'));
    }
    return ListView.builder(
      itemCount: lands.length,
      itemBuilder: (context, index) => LandTile(land: lands[index]),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
