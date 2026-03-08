import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'package:pawsome/main.dart';
import 'package:table_calendar/table_calendar.dart';
import 'read_journal_screen.dart';
import 'package:pawsome/services/notification_service.dart';


class CalendarMoodScreen extends StatefulWidget{
  const CalendarMoodScreen({super.key});

  @override
  State<CalendarMoodScreen> createState() => _CalendarMoodScreenState();
}

class _CalendarMoodScreenState extends State<CalendarMoodScreen> {
  Map<DateTime, String> moodData = {};
  Map<DateTime, String> journalData = {};
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

@override
void initState() {
  super.initState();
  selectedDay = focusedDay;
  initScreen();
}

Future<void> initScreen() async {
  await fetchMoodData();
  await fetchJournalData();
  await checkAndScheduleNotification();
}

  Future<void> checkAndScheduleNotification() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final hasMoodToday = moodData.containsKey(today);
    NotificationService notificationService = NotificationService();
    await notificationService.scheduleNotification(
      hasMoodToday: hasMoodToday
    );
  }

  // Future<void> fetchMoodData() async {
  //   final moodBox = Hive.box('moods');
  //   final journalBox = Hive.box('journals');

  //   final user = FirebaseAuth.instance.currentUser;
  //   final snapshot = await FirebaseFirestore.instance
  //       .collection('users')
  //       .doc(user!.uid)
  //       .collection('moods')
  //       .get(); 
    

  //   final Map<DateTime, String> loaded = {};
  //   for (var doc in snapshot.docs) {
  //     final dateStr = doc.id;
  //     final mood = doc['mood'];
  //     final date = DateTime.parse(dateStr);
  //     loaded[date] = mood;
  //   }

  //   setState(() {
  //     moodData = loaded;
  //   });
  // }

  Future<void> fetchMoodData() async {
  final moodBox = Hive.box('moods');

  final Map<DateTime, String> loaded = {};
  for (var key in moodBox.keys) {
    loaded[DateTime.parse(key)] = moodBox.get(key);
  }

  setState(() {
    moodData = loaded;
  });

  // Optionally: Then update from Firebase if needed
  try {
    final user = FirebaseAuth.instance.currentUser;
    final moods = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('moods')
        .get(); 

    for (var doc in moods.docs) {
      final dateStr = doc.id;
      final mood = doc['mood'];
      final date = DateTime.parse(dateStr);

      // Update Hive too if different
      if (!moodBox.containsKey(dateStr)) {
        moodBox.put(dateStr, mood);
      }

      loaded[date] = mood;
    }

    setState(() {
      moodData = loaded;
    });
  } catch (e) {
    print('Error syncing moods: $e');
  }
}

  Future<void> fetchJournalData() async {
    final journalBox = Hive.box('journals');

    final Map<DateTime, String> loaded = {};
    for (var key in journalBox.keys) {
      loaded[DateTime.parse(key)] = journalBox.get(key);
    }

    setState(() {
      journalData = loaded;
    });

    try {
    final user = FirebaseAuth.instance.currentUser;
    final journal = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('journals')
          .get();

    
    for (var doc in journal.docs) {
        final date = DateTime.parse(doc.id);
        loaded[date] = doc['text'];
      }

    setState(() {
      journalData = loaded;
    });
    print("Loaded journals: ${journalData}");
    } catch (e) {
      print('Error syncing moods: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Calendar'),
      leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.push( 
            context,
            MaterialPageRoute(
              builder: (_) => const MyHomePage()),
            ),
          ),),
      body: Column(
        children:[
        TableCalendar(
        firstDay: DateTime.utc(2024, 1, 1),
        lastDay: DateTime.utc(2026, 12, 31),
        focusedDay: DateTime.now(),
        selectedDayPredicate: (day) => isSameDay(selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            this.selectedDay = selectedDay;
            this.focusedDay = focusedDay;
          });
        },
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, _){
            final mood = moodData[DateTime(day.year, day.month, day.day)];
            if (mood != null) {
              return Center(
                child: Image.asset(
                  mood,
                  width: 28,
                  height: 28,
                ),
              );
            }
            return null;
          },
          selectedBuilder: (context, day, _) {
            final mood = moodData[DateTime(day.year, day.month, day.day)];

            return Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.purple, width: 2),
                shape: BoxShape.circle,
              ),
               alignment: Alignment.center,
                child: mood != null
                    ? Image.asset(mood, width: 32, height: 32)
                    : Text('${day.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
            );
          },
          todayBuilder: (context, day, _) {
            final mood = moodData[DateTime(day.year, day.month, day.day)];
            return Container(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 231, 206, 235),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: mood != null
            ? Image.asset(mood, width: 32, height: 32)
            : Text('${day.day}', style: const TextStyle(fontWeight: FontWeight.bold)),
            );
          },
        ),
      ),
      if(selectedDay != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () {
                 final normalizedDate = DateTime(
                  selectedDay!.year,
                  selectedDay!.month,
                  selectedDay!.day,
                );

                final journalEntry = journalData[normalizedDate];
                if(journalEntry != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReadJournalScreen(
                      date: normalizedDate,
                      content: journalEntry,
                    )
                  )
                );
              } else {
                 ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("No journal entry for that day.")),
                );
              }
              },
              child: const Text("View Journal Entry"),
            ),
          ),
      ]),

    );
  }

}