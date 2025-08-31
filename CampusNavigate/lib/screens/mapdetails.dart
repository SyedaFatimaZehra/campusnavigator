import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MapDetailScreen extends StatelessWidget {
  final String mapId;

  const MapDetailScreen({required this.mapId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Map Details')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('IndoorMaps').doc(mapId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final mapData = snapshot.data!;
          return Column(
            children: [
              Image.network(mapData['imageUrl']),
              const SizedBox(height: 20),
              Text(
                "Name: ${mapData['name']}",
                style: const TextStyle(fontSize: 18),
              ),
              Text(
                "Category: ${mapData['category']}",
                style: const TextStyle(fontSize: 16),
              ),
            ],
          );
        },
      ),
    );
  }
}
