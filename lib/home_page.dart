import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final CollectionReference _itemsCollection =
      FirebaseFirestore.instance.collection('items');

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  bool _showFavoritesOnly = false;

  // Toggle favorite status of an item
  Future<void> _toggleFavorite(String documentId, bool currentStatus) async {
    await _itemsCollection.doc(documentId).update({
      'isFavorite': !currentStatus,
    });
  }

  // Function to show Add or Edit Dialog
  void _showItemDialog(
      {String? documentId, String? currentName, int? currentQuantity}) {
    final bool isEdit = documentId != null;
    if (isEdit) {
      _nameController.text = currentName ?? '';
      _quantityController.text = currentQuantity?.toString() ?? '';
    } else {
      _nameController.clear();
      _quantityController.clear();
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFF3E5F5), // Light lavender background matching screenshot
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28), // High rounded corners
          ),
          title: Text(
            isEdit ? 'Edit Item' : 'Add Item',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
              fontSize: 22,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF009688), width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Quantity',
                  labelStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF009688), width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          actionsAlignment: MainAxisAlignment.end,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Color(0xFF9C27B0), // Purple color from screenshot
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isEdit ? Colors.orange : const Color(0xFF009688),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              onPressed: () async {
                final String name = _nameController.text.trim();
                final int quantity =
                    int.tryParse(_quantityController.text.trim()) ?? 0;

                if (name.isNotEmpty) {
                  if (isEdit) {
                    await _itemsCollection.doc(documentId).update({
                      'name': name,
                      'quantity': quantity,
                    });
                  } else {
                    await _itemsCollection.add({
                      'name': name,
                      'quantity': quantity,
                      'isFavorite': false,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  }
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(
                isEdit ? 'Edit' : 'Save',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  // Delete item confirm dialog
  void _deleteItem(String documentId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Delete Item'),
          content: const Text('Are you sure you want to delete this item?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                await _itemsCollection.doc(documentId).delete();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  // Seed database with EXACT data from screenshot
  Future<void> _seedDatabase() async {
    final List<Map<String, dynamic>> sampleItems = [
      {
        'name': 'Keyboard',
        'quantity': 50,
        'isFavorite': false,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'IEMs',
        'quantity': 50,
        'isFavorite': false,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Gaming Mouse',
        'quantity': 150,
        'isFavorite': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': '45W Charger',
        'quantity': 67,
        'isFavorite': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var item in sampleItems) {
      await _itemsCollection.add(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9E9E9E), // Classic slate-grey background matching screenshot
      appBar: AppBar(
        backgroundColor: const Color(0xFF009688), // Solid teal header
        title: Text(
          widget.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              _showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _showFavoritesOnly
            ? _itemsCollection
                .where('isFavorite', isEqualTo: true)
                .snapshots()
            : _itemsCollection
                .orderBy('createdAt', descending: true)
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(Color(0xFF009688)),
              ),
            );
          }

          final List<DocumentSnapshot> documents =
              snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _showFavoritesOnly
                        ? 'No favorite items found.'
                        : 'No items found.',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF009688),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _seedDatabase,
                    icon: const Icon(Icons.storage),
                    label: const Text(
                      'Seed Task 10 Data',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              final document = documents[index];
              final data = document.data() as Map<String, dynamic>?;
              final String name = data?['name'] ?? 'Unnamed';
              final int quantity = data?['quantity'] ?? 0;
              final bool isFavorite = data?['isFavorite'] ?? false;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Quantity $quantity',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.grey[400],
                          size: 26,
                        ),
                        onPressed: () =>
                            _toggleFavorite(document.id, isFavorite),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange, size: 26),
                        onPressed: () => _showItemDialog(
                          documentId: document.id,
                          currentName: name,
                          currentQuantity: quantity,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red, size: 26),
                        onPressed: () => _deleteItem(document.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(),
        backgroundColor: const Color(0xFF009688),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }
}
