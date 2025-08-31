import 'package:flutter/material.dart';

class PointOfInterestPage extends StatefulWidget {
  @override
  _PointOfInterestPageState createState() => _PointOfInterestPageState();
}

class _PointOfInterestPageState extends State<PointOfInterestPage> {
  int? selectedIndex;

  final List<Map<String, String>> pointsOfInterest = [
    {
      'title': 'Library',
      'description': 'A quiet place full of books and knowledge.',
      'image': 'assets/images/library.jpg',
    },
    {
      'title': 'Cafeteria',
      'description': 'A cozy spot for snacks and coffee.',
      'image': 'assets/images/cafe.jpg',
    },
    {
      'title': 'Swimming Club',
      'description': 'A state-of-the-art swimming facility.',
      'image': 'assets/images/swim.jpg',
    },
    {
      'title': 'Auditorium',
      'description': 'A large hall for events and performances.',
      'image': 'assets/images/audi.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue, // 🔵 AppBar blue
        title: Text(
          'Point of Interest',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        itemCount: pointsOfInterest.length,
        itemBuilder: (context, index) {
          final point = pointsOfInterest[index];
          return Card(
            color: Colors.blue[50], // 🔵 Card light blue background
            margin: EdgeInsets.all(8),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.blue, width: 1), // 🔵 Blue border
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedIndex = selectedIndex == index ? null : index;
                    });
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.asset(
                          point['image']!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          point['title']!,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue, // 🔵 Title text blue
                          ),
                        ),
                      ),
                      if (selectedIndex == index)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
                          child: Text(
                            point['description']!,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.blue[700], // 🔵 Description text dark blue
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
