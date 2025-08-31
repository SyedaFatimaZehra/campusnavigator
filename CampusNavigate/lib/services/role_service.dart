import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../screens/admin_dashboard.dart';
import '../screens/faculty_dashboard.dart';
import '../screens/student_dashboard.dart';

class RoleBasedNavigation extends StatelessWidget {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _authService.getUserRole(FirebaseAuth.instance.currentUser!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const Center(child: Text('Error loading role or no data found'));
        }

        final role = snapshot.data;
        if (role == 'admin') {
          return AdminDashboard();
        } else if (role == 'faculty') {
          return FacultyDashboard();
        } else {
          return StudentDashboard();
        }
      },
    );
  }
}
