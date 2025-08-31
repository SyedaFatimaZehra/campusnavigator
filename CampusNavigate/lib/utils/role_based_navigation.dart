import 'package:cloud_firestore/cloud_firestore.dart';

class RoleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> assignRole(String email, String role) async {
    try {
      // Find user by email
      final userSnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();

      if (userSnapshot.docs.isNotEmpty) {
        // Update role
        final userId = userSnapshot.docs.first.id;
        await _firestore.collection('users').doc(userId).update({'role': role});
      }
    } catch (e) {
      print(e.toString());
    }
  }
}
