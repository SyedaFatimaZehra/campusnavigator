import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class IndoorMapScreen extends StatefulWidget {
  @override
  _IndoorMapScreenState createState() => _IndoorMapScreenState();
}

class _IndoorMapScreenState extends State<IndoorMapScreen> {
  String? startingPoint;
  String? endPoint;
  String? imageUrl;

  List<String> indoorLocations = [];
  List<String> outdoorLocations = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLocations();
  }

  Future<void> fetchLocations() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('IndoorLocations')
          .get();

      Set<String> indoorSet = {};
      Set<String> outdoorSet = {};

      for (var doc in snapshot.docs) {
        indoorSet.add(doc['startpoint']);
        outdoorSet.add(doc['endpoint']);
      }

      setState(() {
        indoorLocations = indoorSet.toList();
        outdoorLocations = outdoorSet.toList();
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching locations: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchImageUrl() async {
    if (startingPoint == null || endPoint == null) return;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('IndoorLocations')
          .where('startpoint', isEqualTo: startingPoint)
          .where('endpoint', isEqualTo: endPoint)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          imageUrl = snapshot.docs.first['imageUrl'];
        });
      } else {
        setState(() {
          imageUrl = 'NO_ROUTE_FOUND';
        });
      }
    } catch (e) {
      print('Error fetching image URL: $e');
    }
  }

  Widget buildDropdown(
    String? value,
    String hint,
    List<String> locationList,
    Function(String?) onChanged,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue, width: 1),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: DropdownButton<String>(
          isExpanded: true,
          value: value,
          hint: Text(hint),
          underline: const SizedBox(),
          items: locationList.map((location) {
            return DropdownMenuItem<String>(
              value: location,
              child: Text(location),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Indoor Navigation"),
        foregroundColor: Colors.white,
        backgroundColor: Colors.blue,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : indoorLocations.isEmpty && outdoorLocations.isEmpty
              ? const Center(child: Text('No locations found.'))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        "Select Starting and End Point:",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: buildDropdown(
                              startingPoint,
                              "Indoor Location (Start Point)",
                              indoorLocations,
                              (value) {
                                setState(() {
                                  startingPoint = value;
                                  imageUrl = null;
                                });
                                if (endPoint != null) fetchImageUrl();
                              },
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: buildDropdown(
                              endPoint,
                              "Indoor Location (End Point)",
                              outdoorLocations,
                              (value) {
                                setState(() {
                                  endPoint = value;
                                  imageUrl = null;
                                });
                                if (startingPoint != null) fetchImageUrl();
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (imageUrl == 'NO_ROUTE_FOUND')
                        const Text(
                          "No route found for the selected starting and end point.",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        )
                      else if (imageUrl != null)
                        Expanded(
                          child: Image.network(
                            imageUrl!,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                const Center(
                              child: Text('Image failed to load!'),
                            ),
                          ),
                        )
                      else
                        const Text(
                          "Please select both a starting and end point.",
                          style: TextStyle(
                            fontSize: 14,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
