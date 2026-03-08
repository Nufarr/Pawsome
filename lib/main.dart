import 'package:flutter/material.dart';
import 'package:pawsome/screens/calendar_mood_screen.dart';
import 'package:pawsome/screens/gratitude_jar_screen.dart';
import 'package:pawsome/screens/meditation_screen.dart';
import 'screens/mood_screens.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'account.dart';
import 'screens/memory_screen.dart';
import 'screens/gallery_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('gratitudes');
  await Hive.openBox('moods');
  await Hive.openBox('journals');
  NotificationService notificationService = NotificationService();
  await notificationService.initNotifications();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawSome',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<void> _ensureLoggedIn() async {
    await AuthService().signInAnonymously();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _ensureLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error: ${snapshot.error}')),
          );
        } else {
          return const MyHomePage();
        }
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
  
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(

        backgroundColor: Colors.purple,

        title: Text('Welcome to PawSome!',),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MoodScreen()),
            );
          },
          child: const Text('Go to Mood Diary'),
        ),
        if (FirebaseAuth.instance.currentUser?.isAnonymous == true)
        ElevatedButton(
          onPressed: () => showUpgradeDialog(context),
          child: const Text("Save My Data"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const CalendarMoodScreen()),
            );
          },
          child: const Text("View Mood Calendar"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
               MaterialPageRoute(builder: (context) => const AddMemoryScreen(),)
            );
          },
          child: const Text("Add a Memory"),
        ),
         ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
               MaterialPageRoute(builder: (context) => const GalleryScreen(),)
            );
          },
          child: const Text("View Memories"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
               MaterialPageRoute(builder: (context) => const GratitudeJarScreen(),)
            );
          },
          child: const Text("Gratitude Jar"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
               MaterialPageRoute(builder: (context) => const MeditationScreen(),)
            );
          },
          child: const Text("Meditation"),
        ),
        ElevatedButton(
          onPressed: () async {
            NotificationService notificationService = NotificationService();
            await notificationService.showNotification(
              title: "How are you feeling today?",
              body: "Don\'t forget to log your mood today!",
            );
          },
          child: const Text("Test Notification"),
        ),
        ],
        )
      ),
      );
  }
}
