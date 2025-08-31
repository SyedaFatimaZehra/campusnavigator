import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageUsersScreen extends StatefulWidget {
  @override
  _ManageUsersScreenState createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _selectedRole;
  String? _selectedUserId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('users').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No users found.'));
                }

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var userDoc = snapshot.data!.docs[index];
                    return ListTile(
                      title: Text(userDoc['name'] ?? 'No Name'),
                      subtitle: Text(userDoc['email'] ?? 'No Email'),
                      trailing: Text(userDoc['role'] ?? 'No Role'),
                      onTap: () {
                        setState(() {
                          _selectedUserId = userDoc.id;
                          _emailController.text = userDoc['email'];
                          _selectedRole = userDoc['role'];
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
          if (_selectedUserId != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Update User Info:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    items: const [
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      DropdownMenuItem(value: 'faculty', child: Text('Faculty')),
                      DropdownMenuItem(value: 'student', child: Text('Student')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Role',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _passwordController,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      if (_emailController.text.isNotEmpty &&
                          _selectedRole != null &&
                          _selectedUserId != null) {
                        _updateUserInfo(
                          _selectedUserId!,
                          _emailController.text,
                          _selectedRole!,
                          _passwordController.text,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please fill all fields.')),
                        );
                      }
                    },
                    child: const Text('Update User Info'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _updateUserInfo(
      String userId, String email, String role, String password) async {
    try {
      // Update user info in Firestore
      Map<String, dynamic> updates = {
        'email': email,
        'role': role,
      };

      if (password.isNotEmpty) {
        updates['password'] = password;
      }

      await _firestore.collection('users').doc(userId).update(updates);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User info updated successfully.')),
      );

      // Clear fields after update
      setState(() {
        _selectedUserId = null;
        _emailController.clear();
        _passwordController.clear();
        _selectedRole = null;
      });
    } catch (e) {
      print("Error updating user info: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update user info.')),
      );
    }
  }
}
