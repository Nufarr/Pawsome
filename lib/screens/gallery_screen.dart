import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pawsome/main.dart';
import 'package:pawsome/screens/fullscreen.dart';
import 'package:intl/intl.dart';

class GalleryScreen extends StatefulWidget{
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  Map<String, List<File>> images = {};

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  DateTime _extractDateFromFile(File file) {
    final name = file.path.split('/').last;
    if (!name.startsWith('memory_')) {
      return DateTime.fromMicrosecondsSinceEpoch(0);
    }
    
    final parts = name.replaceFirst('memory_', '').split('-');
    if(parts.length < 3) {
      return DateTime.fromMicrosecondsSinceEpoch(0);
    }

    final date = '${parts[0]}-${parts[1]}-${parts[2]}';
    return DateTime.tryParse(date) ?? DateTime.fromMicrosecondsSinceEpoch(0);
  }

  Future<void> _loadImages() async {
    final directory = await getApplicationDocumentsDirectory();
    final allFiles = directory.listSync();
    
    final imageFiles = allFiles.where((file) {
      return file is File && file.path.endsWith('.jpg');
    }).map((file) => File(file.path)).toList();

    imageFiles.sort((a, b) {
    final dateA = _extractDateFromFile(a);
    final dateB = _extractDateFromFile(b);
    return dateB.compareTo(dateA);
  });
  

  final Map<String, List<File>> groupedImages = {};

  for (var img in imageFiles) {
    final date = _extractDateFromFile(img);
    final formattedDate = DateFormat('yyyy-MM').format(date);
    groupedImages.putIfAbsent(formattedDate, () => []);
    groupedImages[formattedDate]!.add(img);
    
  }

  setState(() {
    images = groupedImages;
  });

  }

  void _showFullScreen(List<File> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreen(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if(images.isEmpty){
      return Scaffold(
        appBar: AppBar(title: const Text("Memories")),
        body: const Center(child: Text("No memories yet")),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text("Memories"),
      leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white,),
          onPressed: () => Navigator.push( 
            context,
            MaterialPageRoute(
              builder: (_) => const MyHomePage()),
            ),
          ),
        ),

      body: ListView(
        children: images.entries.map((entry) {
          final parsedDate = DateTime.tryParse(entry.key) ?? DateTime.now(); 
          final month = DateFormat('MMMM yyyy').format(parsedDate);
          final grouped = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Text(
                  month,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics:  const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1,
                ),
                itemCount: grouped.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _showFullScreen(grouped, index),
                    child: Image.file(grouped[index], fit: BoxFit.cover),
                  );
                },
              ),
            ],
          );        
        }).toList(),
      )
    );
  }
}
