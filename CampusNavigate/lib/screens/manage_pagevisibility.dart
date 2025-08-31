import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManagePageVisibility extends StatefulWidget {
  @override
  _ManagePageVisibilityState createState() => _ManagePageVisibilityState();
}

class _ManagePageVisibilityState extends State<ManagePageVisibility> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _updateVisibility(String pageId, bool isVisible) async {
    try {
      await _firestore.collection('pageVisibility').doc(pageId).update({
        'isVisible': isVisible,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$pageId visibility updated.')),
      );
    } catch (e) {
      print("Error updating visibility: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update visibility.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Page Visibility'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('pageVisibility').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          var pages = snapshot.data!.docs;

          return ListView.builder(
            itemCount: pages.length,
            itemBuilder: (context, index) {
              var page = pages[index];
              return ListTile(
                title: Text(page['pageName']),
                trailing: Switch(
                  value: page['isVisible'],
                  onChanged: (value) {
                    _updateVisibility(page.id, value);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
