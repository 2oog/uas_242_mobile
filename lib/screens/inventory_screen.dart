import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latihan_database_with_navigations/classes/inventory.dart';
import 'package:latihan_database_with_navigations/database/database_helper.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // --- State Variables ---
  final _skuController = TextEditingController();
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();

  late Future<List<Inventory>> _inventoryItems;

  final Map<String, bool> _storageLocations = {
    'Display': false,
    'Freezer': false,
    'Storage': false,
  };

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // --- Lifecycle Methods ---
  @override
  void initState() {
    super.initState();
    _refreshInventory();
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  // --- UI Helper Methods ---
  void _refreshInventory() {
    setState(() {
      _inventoryItems = DatabaseHelper.instance.getInventoryItems();
    });
  }

  void _clearInputFields() {
    _skuController.clear();
    _nameController.clear();
    _qtyController.clear();
    setState(() {
      _storageLocations.updateAll((key, value) => false);
      _imageFile = null;
    });
    FocusScope.of(context).unfocus();
  }

  void _populateFields(Inventory item) {
    _skuController.text = item.sku;
    _nameController.text = item.name;
    _qtyController.text = item.qty.toString();
    setState(() {
      _storageLocations.updateAll((key, value) => false);
      final locations = item.storageLocation.split(',');
      for (String loc in locations) {
        if (_storageLocations.containsKey(loc.trim())) {
          _storageLocations[loc.trim()] = true;
        }
      }
      _imageFile =
          item.image != null && item.image!.isNotEmpty
              ? File(item.image!)
              : null;
    });
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : Colors.green[700],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      _showSnackBar('Failed to pick image: $e', isError: true);
    }
  }

  // --- Database CRUD Logic ---
  void _saveOrUpdateInventory() async {
    final sku = _skuController.text;
    final name = _nameController.text;
    final qty = int.tryParse(_qtyController.text);

    if (sku.isEmpty || name.isEmpty) {
      _showSnackBar('SKU and Name cannot be empty!', isError: true);
      return;
    }

    if (qty == null) {
      _showSnackBar('Please enter a valid quantity!', isError: true);
      return;
    }

    final selectedLocations =
        _storageLocations.entries
            .where((entry) => entry.value)
            .map((entry) => entry.key)
            .toList();

    if (selectedLocations.isEmpty) {
      _showSnackBar(
        'Please select at least one storage location!',
        isError: true,
      );
      return;
    }
    final storageLocationString = selectedLocations.join(',');

    final existingItem = await DatabaseHelper.instance.getInventoryBySku(sku);

    final item = Inventory(
      sku: sku,
      name: name,
      qty: qty,
      storageLocation: storageLocationString,
      image: _imageFile?.path,
    );

    if (existingItem != null) {
      await DatabaseHelper.instance.updateInventory(item);
      _showSnackBar('Item with SKU "$sku" was updated successfully!');
    } else {
      await DatabaseHelper.instance.insertInventory(item);
      _showSnackBar('New item with SKU "$sku" was saved successfully!');
    }

    _clearInputFields();
    _refreshInventory();
  }

  void _deleteInventory() async {
    final sku = _skuController.text;
    if (sku.isEmpty) {
      _showSnackBar(
        'Please enter the SKU of the item you wish to delete.',
        isError: true,
      );
      return;
    }

    final rowsDeleted = await DatabaseHelper.instance.deleteInventory(sku);
    if (rowsDeleted > 0) {
      _showSnackBar('Item with SKU "$sku" was deleted.');
    } else {
      _showSnackBar('Error: Item with SKU "$sku" not found.', isError: true);
    }
    _clearInputFields();
    _refreshInventory();
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- Input Form Area ---
        Expanded(
          flex: 0,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _skuController,
                  decoration: const InputDecoration(
                    labelText: 'SKU (Primary Key)',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Item Name',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  controller: _qtyController,
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 12,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 8),

                // --- Storage Location Checkboxes ---
                const Text(
                  'Storage Location',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                Row(
                  children:
                      _storageLocations.keys.map((String key) {
                        return Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Checkbox(
                                value: _storageLocations[key],
                                onChanged: (bool? value) {
                                  setState(() {
                                    _storageLocations[key] = value!;
                                  });
                                },
                              ),
                              Text(key),
                            ],
                          ),
                        );
                      }).toList(),
                ),

                // --- Image Picker ---
                const Text(
                  'Product Image',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 80,
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:
                          _imageFile != null
                              ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(_imageFile!, fit: BoxFit.cover),
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap:
                                          () => setState(() {
                                            _imageFile = null;
                                          }),
                                      child: Container(
                                        color: Colors.black54,
                                        child: const Icon(
                                          Icons.delete,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                              : const Icon(
                                Icons.hide_image_outlined,
                                color: Colors.grey,
                                size: 30,
                              ),
                    ),

                    ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                    ),

                    ElevatedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // --- Action Buttons ---
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.save_alt_outlined),
                        label: const Text('Save / Update'),
                        onPressed: _saveOrUpdateInventory,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor:
                              Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete by SKU'),
                        onPressed: _deleteInventory,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor:
                              Theme.of(context).colorScheme.onError,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const Divider(height: 1, thickness: 2),

        // --- Inventory List Area ---
        Expanded(
          child: FutureBuilder<List<Inventory>>(
            future: _inventoryItems,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(child: Text('No items yet. Add one!'));
              } else {
                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: snapshot.data!.length,
                  itemBuilder: (context, index) {
                    Inventory item = snapshot.data![index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 4.0,
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            image:
                                (item.image != null && item.image!.isNotEmpty)
                                    ? DecorationImage(
                                      image: FileImage(File(item.image!)),
                                      fit: BoxFit.cover,
                                    )
                                    : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child:
                              (item.image == null || item.image!.isEmpty)
                                  ? const Icon(
                                    Icons.hide_image_outlined,
                                    color: Colors.grey,
                                  )
                                  : null,
                        ),
                        title: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SKU: ${item.sku} - Qty: ${item.qty}'),
                            Text(
                              'Location: ${item.storageLocation.replaceAll(',', ', ')}',
                              style: TextStyle(
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                        onTap: () => _populateFields(item),
                      ),
                    );
                  },
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
