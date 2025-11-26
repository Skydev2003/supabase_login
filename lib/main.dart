import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_login/screen/auth_screen.dart';
import 'package:supabase_login/screen/home_screen.dart';

// ประกาศตัวแปร supabase ให้เรียกใช้ได้ทั่วแอพ
final supabase = Supabase.instance.client;

void main() async {
  //เปิดระบบภายใน Supabase
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://qozgzudrwjcegkszswpb.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFvemd6dWRyd2pjZWdrc3pzd3BiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwNDYwMjYsImV4cCI6MjA3OTYyMjAyNn0.oAXxhYgheKhotPeSwl4NYmsGKuL_JEweQ0I73sse5ig',
  );

  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  MainApp({super.key});

  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Supabase Note',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // เช็คว่ามีคน Login ค้างไว้ไหม?
      // ถ้ามี (session != null) ให้ไปหน้า Home เลย
      // ถ้าไม่มี ให้ไปหน้า Login
      home: Supabase.instance.client.auth.currentSession != null
          ? const MyhomePage()
          : const AuthScreen(),
    );
  }
}

