import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:doan/utils/user_storage.dart';
import 'package:doan/models/user_model.dart';
import 'package:doan/services/user_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  final String email;
  const RegisterPage({super.key, required this.email});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late TextEditingController emailController;
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: widget.email);
  }

  Future<void> _handleRegister() async {
    final email = emailController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text;

    print('Debug: username = "$username", email = "$email", password = "$password"');

    if (username.isEmpty || password.isEmpty || username.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập đầy đủ thông tin, tên tài khoản không được để trống hoặc chỉ chứa khoảng trắng.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    await UserStorage.saveUser(
      email: email,
      username: username,
      password: password,
    );

    final newUser = UserModel(
      id: const Uuid().v4(), // Sử dụng UUID v4
      email: email,
      name: username,
      farmCount: 0,
      forestCoverage: 0,
      password: password,
      role: 'user',
    );

    try {
      await _userService.createUser(newUser);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng ký thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginPage(email: email)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lỗi: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9CAD41),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Hoàn thiện\nthông tin cá nhân của bạn",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Image(
                      image: AssetImage('assets/icons/nongho.png'),
                      height: 60,
                      width: 60,
                    )
                  ],
                ),
                const SizedBox(height: 30),

                // Email
                TextFormField(
                  controller: emailController,
                  enabled: false,
                  style: const TextStyle(color: Colors.black),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.email),
                    hintText: "Email",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Username
                TextFormField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.person),
                    hintText: "Tên tài khoản",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Password
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.lock),
                    hintText: "Mật khẩu",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Đăng ký
                ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    side: const BorderSide(color: Colors.white),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text("Đăng ký"),
                ),
                const SizedBox(height: 10),

                // Trở về
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Trở về", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}