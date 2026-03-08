import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pawsome/screens/calendar_mood_screen.dart';

class ReadJournalScreen extends StatefulWidget {
  final DateTime date;
  final String content;

  const ReadJournalScreen({
    super.key,
    required this.date,
    required this.content,
  });

  @override
  State<ReadJournalScreen> createState() => _ReadJournalScreenState();
}

class _ReadJournalScreenState extends State<ReadJournalScreen> {
  late TextEditingController _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.content);
  }

  Future<void> _saveUpdatedEntry() async {
    setState(() => _isSaving = true);

    final user = FirebaseAuth.instance.currentUser;
    final todayStr = widget.date.toIso8601String().split('T').first;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('journals')
        .doc(todayStr)
        .update({
      'text': _controller.text.trim(),
      'timestamp': DateTime.now(),
    });

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Journal updated successfully")),
    );
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CalendarMoodScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = widget.date.toLocal().toString().split(' ')[0];

    return Scaffold(
      appBar: AppBar(title: Text("Edit Journal – $dateLabel")),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Edit your journal entry...",
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveUpdatedEntry,
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text("Save Changes"),
              ),
            ],
          ),
        ),
      )

    );
  }
}
