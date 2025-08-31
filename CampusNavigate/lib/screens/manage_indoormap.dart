// Keep existing imports
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageIndoorMap extends StatefulWidget {
  @override
  _ManageIndoorMapState createState() => _ManageIndoorMapState();
}

class _ManageIndoorMapState extends State<ManageIndoorMap> {
  final TextEditingController _startPointController = TextEditingController();
  final TextEditingController _endPointController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _isUploading = false;
  String? previewImageUrl;
  String? _editingDocId; // For update functionality

  Future<void> _uploadOrUpdateData() async {
    if (_startPointController.text.isEmpty ||
        _endPointController.text.isEmpty ||
        _imageUrlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Start Point, End Point aur Image URL are important!')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      if (_editingDocId != null) {
        // Update
        await _firestore.collection('IndoorLocations').doc(_editingDocId).update({
          'startpoint': _startPointController.text.trim(),
          'endpoint': _endPointController.text.trim(),
          'imageUrl': _imageUrlController.text.trim(),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Map Updated!')),
        );
      } else {
        // New Upload
        await _firestore.collection('IndoorLocations').add({
          'startpoint': _startPointController.text.trim(),
          'endpoint': _endPointController.text.trim(),
          'imageUrl': _imageUrlController.text.trim(),
          'created_at': FieldValue.serverTimestamp(),
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Map Uploaded!')),
        );
      }

      _clearForm();
    } catch (e) {
      print('Error during upload/update: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error While Uploading/Updating!')),
      );
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  void _deleteMap(String docId) async {
    try {
      await _firestore.collection('IndoorLocations').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Map Deleted!')),
      );
    } catch (e) {
      print('Delete Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete Failed')),
      );
    }
  }

  void _loadMapDataForEditing(DocumentSnapshot doc) {
    setState(() {
      _editingDocId = doc.id;
      _startPointController.text = doc['startpoint'];
      _endPointController.text = doc['endpoint'];
      _imageUrlController.text = doc['imageUrl'];
      previewImageUrl = doc['imageUrl'];
    });
  }

  void _clearForm() {
    setState(() {
      _editingDocId = null;
      _startPointController.clear();
      _endPointController.clear();
      _imageUrlController.clear();
      previewImageUrl = null;
    });
  }

  void _updatePreviewImage(String url) {
    setState(() {
      previewImageUrl = url.isNotEmpty ? url : null;
    });
  }

  @override
  void dispose() {
    _startPointController.dispose();
    _endPointController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Indoor Maps (with URL)'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _startPointController,
              decoration: InputDecoration(
                labelText: 'Start Point',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _endPointController,
              decoration: InputDecoration(
                labelText: 'End Point',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _imageUrlController,
              decoration: InputDecoration(
                labelText: 'Image URL',
                border: OutlineInputBorder(),
              ),
              onChanged: _updatePreviewImage,
            ),
            SizedBox(height: 20),
            if (previewImageUrl != null)
              Container(
                height: 200,
                child: Image.network(
                  previewImageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(child: Text('Invalid Image URL'));
                  },
                ),
              ),
            SizedBox(height: 20),
            _isUploading
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    icon: Icon(_editingDocId != null ? Icons.update : Icons.upload),
                    label: Text(_editingDocId != null ? 'Update Map' : 'Upload Indoor Map Data'),
                    onPressed: _uploadOrUpdateData,
                  ),
            SizedBox(height: 30),
            Divider(),
            Text("Uploaded Indoor Maps:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('IndoorLocations').orderBy('created_at', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return Center(child: CircularProgressIndicator());

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                  return Text('No Maps Uploaded Yet');

                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    return Card(
                      child: ListTile(
                        title: Text('${doc['startpoint']} → ${doc['endpoint']}'),
                        subtitle: Text(doc['imageUrl']),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: Colors.orange),
                              onPressed: () => _loadMapDataForEditing(doc),
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteMap(doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
