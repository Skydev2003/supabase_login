import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhxeWtmbGl2aGhvcnBxeHFjYnJpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQwMTMxNDcsImV4cCI6MjA3OTU4OTE0N30.HTi6aKOIFwX_OTjzSxvepZFUS0WxSAjytl_ZOQ8avjw',
    url: 'https://hqykflivhhorpqxqcbri.supabase.co',
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Hello World!')),
      ),
    );
  }
}
