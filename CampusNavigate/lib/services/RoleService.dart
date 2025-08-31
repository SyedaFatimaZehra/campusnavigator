import 'package:cloud_firestore/cloud_firestore.dart';

class RoleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> assignRole(String email, String role) async {
    try {
      QuerySnapshot query = await _firestore
          .collection('Users')
          .where('email', isEqualTo: email)
          .get();

      if (query.docs.isNotEmpty) {
        // Update user role
        await _firestore
            .collection('Users')
            .doc(query.docs[0].id)
            .update({'role': role});
        print("Role assigned successfully!");
      } else {
        print("User not found!");
      }
    } catch (e) {
      print("Error assigning role: $e");
    }
  }
}
