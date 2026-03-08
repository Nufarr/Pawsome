
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pawsome/screens/gratitude_jar_screen.dart';

class GratitudeList extends StatefulWidget {
  const GratitudeList({super.key});

  @override
  State<GratitudeList> createState() => _GratitudeListState();
}

class _GratitudeListState extends State<GratitudeList> {
  late Box gratitudeBox;
  
  @override
  void initState() {
    super.initState();
    gratitudeBox = Hive.box('gratitudes');
  }


  void _deleteGratitude(int index) {
    gratitudeBox.deleteAt(index);
    setState(() {});
  }
  @override
  Widget build(BuildContext context) {
    final items = gratitudeBox.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("What I'm Grateful For"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.push( 
            context,
            MaterialPageRoute(
              builder: (_) => const GratitudeJarScreen(),
            ),
          ),
        ),
      ),
      body: items.isEmpty
        ? const Center(
          child: Text(
            "No Gratitudes Yet!",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          )
        : ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index] as Map;
            final text = item['text'] ?? '';
            final fishPath = item['fish'] ?? '';
            return ListTile(
              leading: fishPath.isNotEmpty
                    ? Image.asset(fishPath, width: 40, height: 40)
                    : const Icon(Icons.favorite, color: Colors.purple),
              title: Text(text),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteGratitude(index),
              ),
            );
          },
          )  
    );
  }
}