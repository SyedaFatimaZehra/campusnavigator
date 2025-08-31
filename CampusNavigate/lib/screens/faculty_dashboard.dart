import 'package:campusnavigate/screens/manage_academics.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:campusnavigate/screens/AboutUs.dart';
import 'package:campusnavigate/screens/IndoorMapScreen.dart';
import 'package:campusnavigate/screens/OutdoorMapScreen.dart';

class FacultyDashboard extends StatefulWidget {
  @override
  _FacultyDashboardState createState() => _FacultyDashboardState();
}

class _FacultyDashboardState extends State<FacultyDashboard> {
  String facultyName = "Loading...";
  List<String> newsTitles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFacultyName();
    fetchAnnouncements();
  }

  Future<void> fetchFacultyName() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        setState(() {
          facultyName = userDoc['name'] ?? "Faculty Member";
        });
      }
    } catch (e) {
      print("Error fetching faculty name: $e");
      setState(() {
        facultyName = "Error loading name";
      });
    }
  }

  Future<void> fetchAnnouncements() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('announcements')
          .where('category', isEqualTo: 'Faculty')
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
                const Text(
                  'Campus Navigator',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  facultyName,
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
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
            _buildCarousel(carouselImages),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                'Announcements',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _buildAnnouncementsSection(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildAnnouncementsSection() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    } else if (newsTitles.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text("No Announcements Yet", style: TextStyle(fontSize: 16)),
        ),
      );
    } else {
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: newsTitles.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.yellow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              newsTitles[index],
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      );
    }
  }

  Widget _buildCarousel(List<String> images) {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                images[index],
                height: 200,
                width: 300,
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: 0,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.blue,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.manage_accounts), label: 'ManageStudents'),
        BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Indoor'),
        BottomNavigationBarItem(icon: Icon(Icons.map_outlined), label: 'Outdoor'),
      ],
      onTap: (index) {
        if (index == 0) {
          // Already Home Screen
        } else if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ManageAcademicsScreen()),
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
        }
      },
    );
  }
}
