import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firestore Update Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ProductUpdateScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProductUpdateScreen extends StatefulWidget {
  const ProductUpdateScreen({super.key});

  @override
  State<ProductUpdateScreen> createState() => _ProductUpdateScreenState();
}

class _ProductUpdateScreenState extends State<ProductUpdateScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  bool _isLoading = false;
  String? _docId; // to hold document ID for updating
  String? _message; // for error or success message

  // 🔍 Search by name and fetch document
  Future<void> _searchByName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() {
        _message = "Please enter a name to search.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
      _docId = null;
      _titleController.clear();
      _descController.clear();
    });

    try {
      final query = await FirebaseFirestore.instance
          .collection('task2')
          .where('name', isEqualTo: name)
          .get();

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        _docId = doc.id;

        _titleController.text = doc['title'] ?? '';
        _descController.text = doc['description'] ?? '';

        setState(() {
          _message = "Record found for '$name'. You can update below.";
        });
      } else {
        setState(() {
          _message = "No record found for '$name'.";
        });
      }
    } catch (e) {
      setState(() {
        _message = "Error fetching data: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ✏️ Update Firestore document
  Future<void> _updateData() async {
    if (_docId == null) {
      setState(() {
        _message = "Search for a record before updating.";
      });
      return;
    }

    final title = _titleController.text.trim();
    final desc = _descController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      setState(() {
        _message = "Title and Description cannot be empty.";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      await FirebaseFirestore.instance.collection('task2').doc(_docId).update({
        'title': title,
        'description': desc,
      });

      setState(() {
        _message = "✅ Record updated successfully!";
      });
    } catch (e) {
      setState(() {
        _message = "Error updating data: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firestore Update Example'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔍 Name Search Box
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Enter name to search',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.search),
                    onPressed: _searchByName,
                  ),
                ),
                onSubmitted: (_) => _searchByName(),
              ),
              const SizedBox(height: 20),

              // Title Field
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              // Description Field
              TextField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Update Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _updateData,
                icon: const Icon(Icons.update),
                label: const Text('Update'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 30, vertical: 14),
                ),
              ),

              const SizedBox(height: 20),

              // Loading or Message
              if (_isLoading)
                const CircularProgressIndicator()
              else if (_message != null)
                Text(
                  _message!,
                  style: TextStyle(
                    color: _message!.contains("✅")
                        ? Colors.green
                        : Colors.red,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
