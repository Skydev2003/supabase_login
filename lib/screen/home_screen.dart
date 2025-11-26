import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:supabase_login/screen/auth_screen.dart'; // เช็ค path ให้ถูกนะครับ

class MyhomePage extends StatefulWidget {
  const MyhomePage({super.key});

  @override
  State<MyhomePage> createState() => _MyhomePageState();
}

class _MyhomePageState extends State<MyhomePage> {
  final supabase = Supabase.instance.client;

  // ประกาศตัวแปร Stream (ต้องมี late เพราะเราจะกำหนดค่าใน initState)
  late final Stream<List<Map<String, dynamic>>> _noteStream;

  @override
  void initState() {
    super.initState();

    // 🟢 จุดที่ Error ของคุณเกิดตรงนี้ (ถ้าขาดบรรทัดนี้ไปจะแดงทันที)
    // เราต้องกำหนดค่าให้ _noteStream ทันทีที่เข้าหน้านี้
    _noteStream = supabase
        .from('note_data')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const AuthScreen(),
        ),
      );
    }
  }

  // ฟังก์ชันแก้ไขโน้ต
  void _showEditDialog(
    BuildContext context,
    String id,
    String? currentContent,
  ) {
    final textController = TextEditingController(
      text: currentContent ?? '',
    );
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Edit Note'),
          contentPadding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: textController,
              autofocus: true,
              onFieldSubmitted: (value) async {
                await supabase
                    .from('note_data')
                    .update({'content': value})
                    .eq('id', id);

                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // ฟังก์ชันเพิ่มโน้ต
  void _addNote(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Add Note'),
          contentPadding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'พิมพ์ข้อความ...',
              ),
              onFieldSubmitted: (value) async {
                if (value.isEmpty) return;
                await supabase.from('note_data').insert({
                  'content': value,
                  'user_id': supabase.auth.currentUser!.id,
                });
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // ฟังก์ชันลบโน้ต
  Future<void> _deleteContent(String id) async {
    await supabase.from('note_data').delete().eq('id', id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(
        255,
        45,
        45,
        45,
      ),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(
          255,
          18,
          191,
          24,
        ),
        title: const Text('My Notes'),
        actions: [
          IconButton(
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream:
            _noteStream, // ตรงนี้แหละครับที่มันแดงถ้าข้างบนไม่มีค่า
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          final notes = snapshot.data!;

          if (notes.isEmpty) {
            return const Center(
              child: Text(
                'ข้อมูลว่างเปล่า',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return ListTile(
                onTap: () => _showEditDialog(
                  context,
                  note['id'],
                  note['content'],
                ),
                title: Text(
                  note['content'] ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.redAccent,
                  ),
                  onPressed: () =>
                      _deleteContent(note['id']),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNote(context),
        backgroundColor: const Color.fromARGB(
          255,
          18,
          191,
          24,
        ),
        child: const Icon(Icons.edit),
      ),
    );
  }
}
