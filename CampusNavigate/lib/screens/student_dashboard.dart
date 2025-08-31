import 'package:campusnavigate/screens/AboutUs.dart';
import 'package:campusnavigate/screens/IndoorMapScreen.dart';
import 'package:campusnavigate/screens/OutdoorMapScreen.dart';
import 'package:campusnavigate/screens/pointofinterest.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentDashboard extends StatefulWidget {
  @override
  _StudentDashboardState createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  String userName = "Loading...";
  List<Map<String, dynamic>> indoorMaps = [];
  List<String> newsTitles = [];
  bool isLoading = true; // ✅ Added this line

  @override
  void initState() {
    super.initState();
    fetchUserName();
    fetchIndoorMaps();
    fetchAnnouncements();
  }

  Future<void> fetchUserName() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        setState(() {
          userName = userDoc['name'];
        });
      }
    } catch (e) {
      print("Error fetching user name: $e");
      setState(() {
        userName = "Error loading name";
      });
    }
  }

  Future<void> fetchIndoorMaps() async {
    try {
      QuerySnapshot mapSnapshot = await FirebaseFirestore.instance
          .collection('IndoorMap')
          .where('enabled', isEqualTo: true)
          .get();
      setState(() {
        indoorMaps = mapSnapshot.docs.map((doc) => {
          "name": doc["name"],
          "description": doc["description"],
          "image": doc["image"],
        }).toList();
      });
    } catch (e) {
      print("Error fetching indoor maps: $e");
    }
  }

  Future<void> fetchAnnouncements() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('announcements')
          .where('category', isEqualTo: 'Student')
          .orderBy('timestamp', descending: true)
          .get();

      List<String> announcements = snapshot.docs
          .map((doc) => doc['message'].toString())
          .toList();

      setState(() {
        newsTitles = announcements;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching faculty announcements: $e');
      setState(() {
        isLoading = false;
      });
    }
  }



  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      print("Error logging out: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> carouselImages = [
      'assets/images/admissions_open.jpg',
      'assets/images/exam_schedule.jpg',
      'assets/images/convocation_volunteers.jpg',
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset('assets/images/logo.png', height: 40),
                const SizedBox(width: 8),
                const Text('Campus Navigator',
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ],
            ),
            Row(
              children: [
                Text(userName,
                    style: const TextStyle(fontSize: 16, color: Colors.white)),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: logout,
                ),
              ],
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: carouselImages.length,
                itemBuilder: (context, index) {
                  return _carouselImage(carouselImages[index]);
                },
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: const Text(
                'Announcements',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 10),
            newsTitles.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: newsTitles.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    newsTitles[index],
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: indoorMaps.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(indoorMaps[index]["name"]),
                  subtitle: Text(indoorMaps[index]["description"]),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // 👈 Important for showing all labels/icons
        currentIndex: 0,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.blue,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info),
            label: 'About',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Indoor',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            label: 'Outdoor',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.interests_outlined),
            label: 'POI',
          ),

        ],


        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AboutUsPage()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => IndoorMapScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => OutdoorMapScreen()),
            );
          } else if (index == 4) { // 👈 Yeh naya condition add karo
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PointOfInterestPage()),
            );
          }
        },

      ),
    );
  }

  Widget _carouselImage(String imagePath) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          imagePath,
          height: 200,
          width: 300,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
