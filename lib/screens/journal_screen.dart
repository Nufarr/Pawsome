import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'package:pawsome/main.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _controller = TextEditingController();

  Future<void> _saveJournal() async {
    print("Saving journal...");
    final user = FirebaseAuth.instance.currentUser;
    final today = DateTime.now().toIso8601String().split('T').first;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('journals')
        .doc(today)
        .set({
      'text': _controller.text.trim(),
      'timestamp': DateTime.now(),
    });
    final journalBox = Hive.box('journals');
    journalBox.put(today, _controller.text.trim());
    print("Journal saved!");
    if(!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MyHomePage()),
    );  // se intoarce la ecranul principal daca e salvat
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your Journal")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Write what's on your mind:",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Start writing...",
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saveJournal,
              child: const Text("Save Entry"),
            )
          ],
        ),
      ),
    );
  }
}
