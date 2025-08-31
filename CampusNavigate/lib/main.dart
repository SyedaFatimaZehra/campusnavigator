import 'package:campusnavigate/screens/admin_dashboard.dart';
import 'package:campusnavigate/screens/faculty_dashboard.dart';
import 'package:campusnavigate/screens/signup_page.dart';
import 'package:campusnavigate/screens/student_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_page.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, // Firebase options for current platform
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'virtual_campus_navigator',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/login', // Set the initial route
      routes: {
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignupPage(),
        '/studentDashboard': (context) => StudentDashboard(), // Student dashboard
        '/facultyDashboard': (context) => FacultyDashboard(), // Faculty dashboard
        '/adminDashboard': (context) => AdminDashboard(),     // Admin dashboard
      },

    );
  }
}