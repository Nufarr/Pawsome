import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'journal_screen.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  String? selectedMood;
  final List<String> moods = [
    'assets/moods/happy.png',
    'assets/moods/ok.png',
    'assets/moods/sleepy.png',
    'assets/moods/sad.png',
    'assets/moods/angry.png',
  ]; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Diary'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'How are you feeling today?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 24,
              alignment: WrapAlignment.center,
              children: moods.map((mood) {
                final isSelected = mood == selectedMood;

                return GestureDetector(
                  onTap: () async{
                    setState(() {
                      selectedMood = mood;
                    });

                    final user = FirebaseAuth.instance.currentUser;
                    final today = DateTime.now().toIso8601String().split('T')[0];
                    final moodBox = Hive.box('moods');
                    moodBox.put(today, mood);
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user!.uid)
                        .collection('moods')
                        .doc(today)
                        .set({
                          'mood': mood,
                          'timestamp': Timestamp.now(),
                        });
                  },
                  child: Opacity(
                    opacity: isSelected ? 1.0 : 0.5,
                    child: Image.asset(
                      mood,
                      width: 56,
                      height: 56,
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            if (selectedMood == 'assets/moods/happy.png')
              Text(
                'Yey, you are happy!',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.purple.shade700,
                ),
              ),
            if (selectedMood == 'assets/moods/ok.png')
              Text(
                'Glad to hear you are well!',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.purple.shade700,
                ),
              ),
            if (selectedMood == 'assets/moods/sad.png')
              Text(
                'Sorry to hear about that.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.purple.shade700,
                ),
              ),
            if (selectedMood == 'assets/moods/angry.png')
              Text(
                'Please calm down. Take a deep breath.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.purple.shade700,
                ),
              ),
            if (selectedMood == 'assets/moods/sleepy.png')
              Text(
                'I am sure you had a long day.',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.purple.shade700,
                ),
              ),
            if (selectedMood != null)
              Column(
                children: [
                  const SizedBox(height: 32),
                  const Text('Want to talk about it?', 
                    style: TextStyle(fontSize:18)
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text("No"),
                      ),
                    const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const JournalScreen(),
                            ),
                          );
                        },
                         child: const Text("Yes"),
                      ),
                    ],
                  ),
                ],
                ),
          ],
        ),
      ),
    );
  }
}