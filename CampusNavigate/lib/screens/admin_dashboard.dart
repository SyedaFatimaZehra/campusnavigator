// Admin Dashboard Code
import 'package:campusnavigate/screens/manage_indoormap.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'manage_academics.dart';
import 'manage_users.dart';

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String adminName = "Loading...";
  int _currentIndex = 0;
  bool isIndoorMapEnabled = true;
  bool isOutdoorMapEnabled = true;

  @override
  void initState() {
    super.initState();
    fetchAdminName();
    fetchVisibilitySettings();
  }

  Future<void> fetchAdminName() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot adminDoc =
        await _firestore.collection('users').doc(user.uid).get();

        setState(() {
          adminName = adminDoc['name'] ?? "Admin";
        });
      }
    } catch (e) {
      print("Error fetching admin name: $e");
      setState(() {
        adminName = "Error loading name";
      });
    }
  }

  Future<void> fetchVisibilitySettings() async {
    try {
      DocumentSnapshot settingsDoc =
      await _firestore.collection('settings').doc('visibility').get();

      setState(() {
        isIndoorMapEnabled = settingsDoc['indoorMap'] ?? true;
        isOutdoorMapEnabled = settingsDoc['outdoorMap'] ?? true;
      });
    } catch (e) {
      print("Error fetching visibility settings: $e");
    }
  }

  void updateVisibilitySettings(String key, bool value) async {
    try {
      await _firestore
          .collection('settings')
          .doc('visibility')
          .set({key: value}, SetOptions(merge: true));
      setState(() {
        if (key == 'indoorMap') {
          isIndoorMapEnabled = value;
        } else if (key == 'outdoorMap') {
          isOutdoorMapEnabled = value;
        }
      });
    } catch (e) {
      print("Error updating visibility settings: $e");
    }
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      ManageAcademicsScreen(),
      ManageIndoorMap(),
      ManageUsersScreen(),
      _buildProfileUpdate(),
      _buildVisibilityToggle(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard - $adminName'),
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'Manage Academics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Manage Maps',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group),
            label: 'Manage Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile Update',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.visibility),
            label: 'Visibility Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildProfileUpdate() {
    return Container(/* Your profile update implementation */);
  }

  Widget _buildVisibilityToggle() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Toggle Visibility:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SwitchListTile(
            title: const Text('Enable Indoor Map'),
            value: isIndoorMapEnabled,
            onChanged: (value) => updateVisibilitySettings('indoorMap', value),
          ),
          SwitchListTile(
            title: const Text('Enable Outdoor Map'),
            value: isOutdoorMapEnabled,
            onChanged: (value) => updateVisibilitySettings('outdoorMap', value),
          ),
        ],
      ),
    );
  }
}