import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pawsome/main.dart';
import 'package:pawsome/screens/gratitude_list.dart';

class GratitudeJarScreen extends StatefulWidget {
  const GratitudeJarScreen({super.key});

  @override
  State<GratitudeJarScreen> createState() => _GratitudeJarScreenState();
}

class _GratitudeJarScreenState extends State<GratitudeJarScreen> {
  late Box gratitudeBox;
  List<_FallingFish> fallingFishs = [];

  final double jarHeight = 400;
  final double jarWidth = 200;
  final double bottomPadding = 130;

  final List<String> fishPaths = [
    'assets/fishes/pink.png',
    'assets/fishes/green.png',
    'assets/fishes/purple.png',
    'assets/fishes/yellow.png',
  ];

  @override
  void initState() {
    super.initState();
    gratitudeBox = Hive.box('gratitudes');
    _initializeFishs();
  }

  void _initializeFishs() {
    fallingFishs = List.generate(gratitudeBox.length, (index) => _createNewFish(index, landed: true));
  }

  _FallingFish _createNewFish(int index, {bool landed = false}) {
    final random = Random();
    return _FallingFish(
      horizontalOffset: (random.nextDouble() * 120) - 60,
      rotation: (random.nextDouble() * pi / 2) - (pi / 4),
      size: 26 + random.nextDouble() * 10,
      stackLevel: index ~/ 10,
      isNew: !landed,
      top: landed ? (jarHeight - bottomPadding) - ((index ~/ 7) * 22) : -50,
      imagePath: gratitudeBox.getAt(index)['fish'] ?? fishPaths[random.nextInt(fishPaths.length)],
    );
  }

  Future<void> addGratitude() async {
    final TextEditingController textController = TextEditingController();
    String selectedFish = fishPaths.first;

    final result = await showDialog<Map<String,String>>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Gratitude"),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setStateDialog) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: textController,
                      decoration: const InputDecoration(hintText: "I am grateful for..."),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: fishPaths.map((path) {
                        return GestureDetector(
                          onTap: () {
                            setStateDialog(() {
                              selectedFish = path;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              border: Border.all(color: selectedFish == path ? Colors.purple : Colors.transparent, width: 2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Image.asset(path, height: 40, width: 40),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                if (textController.text.isNotEmpty) {
                  Navigator.pop(context, 
                  {
                    'text': textController.text.trim(),
                    'fish': selectedFish,
                  });
                }
              },
              child: const Text("Add"),
            ),
            
          ],
        );
      },
    );

    if (result != null && result.isNotEmpty) {
      gratitudeBox.add(result);
      setState(() {
        final newFish = _createNewFish(fallingFishs.length);
        fallingFishs.add(newFish);
      });

      // Delay to animate the fall
      Future.delayed(const Duration(milliseconds: 50), () {
        setState(() {
          final newFish = fallingFishs.last;
          newFish.top = (jarHeight - bottomPadding) - (newFish.stackLevel * 22);
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gratitude Jar"),
         leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.push( 
            context,
            MaterialPageRoute(
              builder: (_) => const MyHomePage(),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: jarWidth,
                height: jarHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Image.asset('assets/purplejar.PNG', fit: BoxFit.contain),
                    ),
                    ...fallingFishs.asMap().entries.map((entry) {
                      final fish = entry.value;

                      return fish.isNew
                          ? AnimatedPositioned(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.bounceOut,
                              top: fish.top ?? -50,
                              left: (jarWidth / 2) + fish.horizontalOffset - (fish.size / 2),
                              child: Transform.rotate(
                                angle: fish.rotation,
                                child: Image.asset(fish.imagePath, width: fish.size, height: fish.size),
                              ),
                              onEnd: () {
                                setState(() {
                                  fish.isNew = false;
                                });
                              },
                            )
                          : Positioned(
                              top: fish.top ?? (jarHeight - bottomPadding) - (fish.stackLevel * 22),
                              left: (jarWidth / 2) + fish.horizontalOffset - (fish.size / 2),
                              child: Transform.rotate(
                                angle: fish.rotation,
                                child: Image.asset(fish.imagePath, width: fish.size, height: fish.size),
                              ),
                            );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: addGratitude,
                child: const Text('Add something you are grateful for'),
              ),
              const SizedBox(height: 16),
              
              ElevatedButton(
                onPressed: ()  {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GratitudeList()),
                  );
                },
                child: const Text('View List'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _FallingFish {
  double horizontalOffset;
  double rotation;
  double size;
  int stackLevel;
  bool isNew;
  double? top;
  String imagePath;

  _FallingFish({
    required this.horizontalOffset,
    required this.rotation,
    required this.size,
    required this.stackLevel,
    required this.imagePath,
    this.isNew = false,
    this.top,
  });
}
