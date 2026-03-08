import 'dart:io';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:pawsome/screens/gallery_screen.dart';

class FullScreen extends StatefulWidget{
  final List<File> images;
  final int initialIndex;

  const FullScreen({
    super.key,
    required this.images, 
    required this.initialIndex
    });

  @override
  State<FullScreen> createState() => _FullScreenState();
}

class _FullScreenState extends State<FullScreen> {
  late PageController _pageController;
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: currentIndex);
  }

  void _confirmDelete() async{
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete this memory?"),
          content: const Text("Are you sure you want to delete this memory"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push( 
                context,
                MaterialPageRoute(
                  builder: (_) => const GalleryScreen(),
                ),
              ),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      final imeageFile = widget.images[currentIndex];

      if(await imeageFile.exists()){
        await imeageFile.delete();
      }

      setState(() {
        widget.images.removeAt(currentIndex);
      });

      if(widget.images.isEmpty){
         if (!mounted) return;
        (Navigator.push( 
          context,
          MaterialPageRoute(
            builder: (_) => const GalleryScreen(),
          ),
      ));
      } else if(currentIndex >= widget.images.length){
        currentIndex = widget.images.length - 1;
      }

      if (!mounted) return;
      Navigator.push( 
        context,
        MaterialPageRoute(
          builder: (_) => const GalleryScreen(),
        ),
      );
      setState(() {});
    }
    
  }

  Future<String> _loadNote(File imageFile) async {
  final name = imageFile.path.split('/').last; // memory_YYYY-MM-DD-TIMESTAMP.jpg
  final base = name.replaceFirst('memory_', '').replaceAll('.jpg', '');
  final notePath = '${imageFile.parent.path}/note_$base.txt';
  final noteFile = File(notePath);

  if (await noteFile.exists()) {
    return noteFile.readAsString();
  }
  return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white,),
          onPressed: () => Navigator.push( 
            context,
            MaterialPageRoute(
              builder: (_) => const GalleryScreen(),
            ),
          ),
        ),
        title: Text("Image ${currentIndex + 1} of ${widget.images.length}"),
      ),
      body: Stack(
        children: [
          PhotoViewGallery.builder(
          itemCount: widget.images.length,
          pageController: _pageController,
          onPageChanged: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          builder: (context, index) {
            return PhotoViewGalleryPageOptions(
              imageProvider: FileImage(widget.images[index]),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 2,
            );
          },
        ),
        if (widget.images.isNotEmpty)
        Positioned(
          bottom: 100,
          left: 24,
          right: 24,
          child: FutureBuilder<String>(
            future: _loadNote(widget.images[currentIndex]),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) return const SizedBox.shrink();
              final note = snapshot.data ?? '';
              if (note.isEmpty) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  note,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              );
            },
          ),
        ),
        
        Positioned(
          bottom: 32,
          right: 24,
          child: FloatingActionButton(
            backgroundColor: Colors.redAccent,
            onPressed: _confirmDelete,
            child: const Icon(Icons.delete),
          ),
        ),
      ],) 
    );
  }
}