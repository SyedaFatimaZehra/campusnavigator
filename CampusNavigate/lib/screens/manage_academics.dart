import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageAcademicsScreen extends StatefulWidget {
  @override
  _ManageAcademicsScreenState createState() => _ManageAcademicsScreenState();
}

class _ManageAcademicsScreenState extends State<ManageAcademicsScreen> {
  final TextEditingController _announcementController = TextEditingController();
  String _selectedCategory = 'Student';

  // Add announcement to Firestore
  void _addAnnouncement() async {
    if (_announcementController.text.isNotEmpty) {
      await FirebaseFirestore.instance.collection('announcements').add({
        'message': _announcementController.text,
        'category': _selectedCategory,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _announcementController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcement added successfully!')),
      );
    }
  }

  // Delete announcement from Firestore using document ID
  void _deleteAnnouncement(String docId) async {
    await FirebaseFirestore.instance.collection('announcements').doc(docId).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Announcement deleted successfully!')),
    );
  }

  // Build the announcement list using Firestore stream
  Widget _buildAnnouncementList(String category) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('announcements')
          .where('category', isEqualTo: category)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No announcements yet'));
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                title: Text(doc['message']),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteAnnouncement(doc.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Academics'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Category dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              items: const [
                DropdownMenuItem(value: 'Student', child: Text('Student')),
                DropdownMenuItem(value: 'Faculty', child: Text('Faculty')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Select Category',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Announcement input field
            TextField(
              controller: _announcementController,
              decoration: const InputDecoration(
                labelText: 'Add New Announcement',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Add button
            ElevatedButton(
              onPressed: _addAnnouncement,
              child: const Text('Add Announcement'),
            ),
            const SizedBox(height: 20),

            // Announcements list
            Expanded(
              child: _buildAnnouncementList(_selectedCategory),
            ),
          ],
        ),
      ),
    );
  }
}
