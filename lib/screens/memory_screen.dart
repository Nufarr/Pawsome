import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class AddMemoryScreen extends StatefulWidget {
  const AddMemoryScreen({super.key});

  @override
  State<AddMemoryScreen> createState() => _AddMemoryScreenState();
}

class _AddMemoryScreenState extends State<AddMemoryScreen> {
  File? image;
  bool _isLoading = false;
  final TextEditingController _textController = TextEditingController();
  String? savedPath;

  Future<void> _pickImage({bool fromCamera = false}) async {
    final pickedFile = await ImagePicker().pickImage(
    source: fromCamera ? ImageSource.camera : ImageSource.gallery,
  );
    if (pickedFile != null) {
      setState(() {
        image = File(pickedFile.path);
      });
    }
  }

  Future<File> compressImage(File file) async {
  final targetPath = '${file.parent.path}/compressed_${file.path.split('/').last}';

  final XFile? compressedXFile = await FlutterImageCompress.compressAndGetFile(
    file.absolute.path,
    targetPath,
    quality: 70,
  );

  if (compressedXFile != null) {
    return File(compressedXFile.path);  
  } else {
    return file;
  }
}

  Future<void> _saveMemory() async {
    if (image == null) return;
    setState(() {
      _isLoading = true;
    });

    try{
      final directory = await getApplicationDocumentsDirectory();
      final today = DateTime.now().toIso8601String().split('T').first;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'memory_$today-$timestamp.jpg';
      final localPath = '${directory.path}/$fileName';

      final savedImage = await image!.copy(localPath);
      print('Image saved locally at: ${savedImage.path}');

      final notePath = '${directory.path}/note_$today-$timestamp.txt';
      final noteFile = File(notePath);
      await noteFile.writeAsString(_textController.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Memory saved successfully!"),
          duration: Duration(seconds: 2),
        ),
      );

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      print('Error saving memory: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to save memory."),
          duration: Duration(seconds: 2),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Memory")),
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: image == null
          ? Center(
            child: Column(
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: const Text("Take Photo"),
                onPressed: () => _pickImage(fromCamera: true),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.image),
                label: const Text("Pick Image"),
                onPressed: () => _pickImage(fromCamera: false),
              ),
            ]))
          : Column(
            children: [
              Image.file(image!, height: 200, width: double.infinity, fit: BoxFit.cover),
              const SizedBox(height: 16),
              TextField(
                controller: _textController,
                decoration: const InputDecoration(
                  labelText: "How did this make you feel?",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: const Text("Take Photo"),
                onPressed: () => _pickImage(fromCamera: true),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.image),
                label: const Text("Pick Image"),
                onPressed: () => _pickImage(fromCamera: false),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveMemory,
                child: _isLoading ? const CircularProgressIndicator() : const Text("Upload Memory"),
              ),
            ],) 
      ),
    );
  }

}