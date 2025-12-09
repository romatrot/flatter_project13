import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'note.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const NotesScreen(),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _controller = TextEditingController();
  List<Note> _notes = [];

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  // Завантажуємо нотатки з БД
  void _loadNotes() async {
    final notes = await DatabaseHelper.instance.getNotes();
    if (mounted) {
      setState(() {
        _notes = notes;
      });
    }
  }

  // Додаємо нову нотатку
  void _addNote() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return; // Валідація

    final note = Note(
      content: text,
      date: DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
    );

    await DatabaseHelper.instance.insertNote(note);

    if (mounted) {
      setState(() {
        _notes.insert(0, note); // LIFO – нова нотатка зверху
        _controller.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter note',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addNote,
              child: const Text('Add Note'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _notes.isEmpty
                  ? const Center(child: Text('No notes yet'))
                  : ListView.builder(
                itemCount: _notes.length,
                itemBuilder: (context, index) {
                  final note = _notes[index];
                  return Card(
                    child: ListTile(
                      title: Text(note.content),
                      subtitle: Text(note.date),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
