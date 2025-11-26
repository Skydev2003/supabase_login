import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_login/screen/home_screen.dart'; // เช็ค path ให้ถูกนะครับ

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final supabase = Supabase.instance.client;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isLogin = true;

  @override
  void initState() {
    super.initState();
    _setupAuthListener();
  }

  void _setupAuthListener() {
    // 🟢 ดักฟังเหตุการณ์ Auth
    supabase.auth.onAuthStateChange.listen((data) {
      final event = data.event;

      // ถ้าเป็นเหตุการณ์ "กู้คืนรหัสผ่าน" (กดลิงก์ Reset Password)
      if (event == AuthChangeEvent.passwordRecovery) {
        if (mounted) {
          // เด้ง Dialog เปลี่ยนรหัสที่หน้านี้เลย!
          _showResetPasswordDialog();
        }
      }

      // หมายเหตุ: ผมเอาโค้ดที่เด้งไป Home อัตโนมัติออกแล้ว
      // เพื่อให้มันหยุดรอที่หน้านี้ให้คุณเปลี่ยนรหัสก่อน
    });
  }

  // 🟢 ฟังก์ชันแสดงกล่องตั้งรหัสผ่านใหม่ (ย้ายมาไว้หน้านี้)
  void _showResetPasswordDialog() {
    final newPasswordController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false, // ห้ามกดปิด
      builder: (context) {
        return AlertDialog(
          title: const Text('ตั้งรหัสผ่านใหม่'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('กรุณาตั้งรหัสผ่านใหม่ของคุณ'),
              const SizedBox(height: 10),
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'รหัสผ่านใหม่',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.key),
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () async {
                final newPassword = newPasswordController
                    .text
                    .trim();
                if (newPassword.length < 6) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'รหัสผ่านต้องมีอย่างน้อย 6 ตัว',
                      ),
                    ),
                  );
                  return;
                }

                try {
                  // 1. อัปเดตรหัสผ่าน
                  await supabase.auth.updateUser(
                    UserAttributes(password: newPassword),
                  );

                  if (context.mounted) {
                    Navigator.of(
                      context,
                    ).pop(); // ปิด Dialog
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(
                      const SnackBar(
                        content: Text('เปลี่ยนรหัสสำเร็จ'),
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('บันทึกและเข้าใช้งาน'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMsg('กรุณากรอกอีเมลก่อนนะครับ', isError: true);
      return;
    }

    try {
      await supabase.auth.resetPasswordForEmail(
        email,
        redirectTo:
            'io.supabase.flutterquickstart://login-callback/',
      );
      _showMsg('ส่งลิงก์รีเซ็ตไปที่ $email แล้วครับ');
    } catch (e) {
      _showMsg('เกิดข้อผิดพลาด: $e', isError: true);
    }
  }

  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MyhomePage(),
          ),
        );
      }
    } on AuthException catch (e) {
      _showMsg(e.message, isError: true);
    } catch (e) {
      _showMsg('Error: $e', isError: true);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _signUp() async {
    setState(() => _isLoading = true);
    try {
      final AuthResponse res = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (res.user != null) {
        // เช็คว่ายังมีตาราง profiles อยู่ไหม ถ้าไม่มีให้ลบส่วนนี้
        // await supabase.from('profiles').insert({'id': res.user!.id, 'email': _emailController.text.trim()});
      }
      if (mounted) {
        _showMsg('สมัครสมาชิกเรียบร้อย!');
        setState(() => _isLogin = true);
      }
    } on AuthException catch (e) {
      _showMsg(e.message, isError: true);
    } catch (e) {
      _showMsg('Error: $e', isError: true);
    }
    setState(() => _isLoading = false);
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError
            ? Colors.red
            : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 35, 35, 35),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Supabase",
                  style: TextStyle(
                    color: Color.fromARGB(255, 41, 240, 48),
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                TextField(
                  controller: _emailController,
                  cursorColor: Colors.white,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'อีเมล',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    prefixIcon: Icon(Icons.email),
                    prefixIconColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _passwordController,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'รหัสผ่าน',
                    labelStyle: TextStyle(
                      color: Colors.white,
                    ),
                    prefixIcon: Icon(Icons.lock),
                    prefixIconColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : (_isLogin ? _signIn : _signUp),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(
                        255,
                        0,
                        159,
                        24,
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : Text(
                            _isLogin
                                ? 'เข้าสู่ระบบ'
                                : 'สมัครสมาชิก',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => setState(
                        () => _isLogin = !_isLogin,
                      ),
                      child: Text(
                        _isLogin
                            ? 'ยังไม่มีบัญชี? สมัครเลย'
                            : 'มีบัญชีแล้ว? กลับไปล็อกอิน',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (_isLogin)
                      TextButton(
                        onPressed: _resetPassword,
                        child: const Text(
                          'ลืมรหัสผ่าน?',
                          style: TextStyle(
                            color: Color.fromARGB(255, 255, 143, 135),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
