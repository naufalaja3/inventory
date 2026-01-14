import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/item_model.dart';
import '../models/category_model.dart';
import '../models/location_model.dart';

class EditStockScreen extends StatefulWidget {
  final Item item;

  const EditStockScreen({super.key, required this.item});

  @override
  _EditStockScreenState createState() => _EditStockScreenState();
}

class _EditStockScreenState extends State<EditStockScreen> {
  late TextEditingController _nameController;
  late String _selectedCategory;
  late String _selectedLocation;
  late int _quantity;
  String? _imagePath;  
  final ImagePicker _picker = ImagePicker(); 


  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _selectedCategory = widget.item.category;
    _selectedLocation = widget.item.location;
    _quantity = widget.item.quantity;
    _imagePath = widget.item.imagePath;
  }

  // FUNGSI UNTUK PILIH FOTO
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _imagePath = image.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  // DIALOG PILIH SUMBER FOTO
  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt, color: Color(0xFF5B7FC7)),
              title: Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_library, color: Color(0xFF5B7FC7)),
              title: Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // FUNGSI HAPUS FOTO
  void _removeImage() {
    setState(() {
      _imagePath = null;
    });
  }

  void _updateItem() {
    widget.item.name = _nameController.text;
    widget.item.category = _selectedCategory;
    widget.item.location = _selectedLocation;
    widget.item.quantity = _quantity;
    widget.item.imagePath = _imagePath;  
    widget.item.save();

    Navigator.pop(context);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Item updated successfully!')),
    );
  }

  void _deleteItem() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Confirm Delete', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'Are you sure want delete this item?\n"${widget.item.name}" will be removed from the inventory',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              widget.item.delete();
              Navigator.pop(context);
              Navigator.pop(context);
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Item deleted successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Stock'),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // FOTO SECTION 
          Text('Item Photo (Optional)', style: TextStyle(fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Center(
            child: Stack(
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!, width: 2),
                  ),
                  child: _imagePath != null && _imagePath!.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_imagePath!),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(Icons.add_photo_alternate, size: 60, color: Colors.grey[400]);
                            },
                          ),
                        )
                      : Icon(Icons.add_photo_alternate, size: 60, color: Colors.grey[400]),
                ),
                if (_imagePath != null && _imagePath!.isNotEmpty)
                  Positioned(
                    top: 5,
                    right: 5,
                    child: GestureDetector(
                      onTap: _removeImage,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Center(
            child: ElevatedButton.icon(
              onPressed: _showImageSourceDialog,
              icon: Icon(Icons.camera_alt),
              label: Text(_imagePath == null || _imagePath!.isEmpty ? 'Add Photo' : 'Change Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF5B7FC7),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          SizedBox(height: 24),

          // Item Name
          Text('Item Name', style: TextStyle(fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          TextField(
            controller: _nameController,
            style: TextStyle(color: Colors.black), // TEXT HITAM
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          SizedBox(height: 20),

          // Category
          Text('Category', style: TextStyle(fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            style: TextStyle(color: Colors.black),
            dropdownColor: Colors.white,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            items: Hive.box<Category>('categories').values.map((category) {  // ← Ambil dari Hive
              return DropdownMenuItem(
                value: category.name,  // ← Pakai category.name (karena Category adalah object)
                child: Text(category.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategory = value!;
              });
            },
          ),
          SizedBox(height: 20),

          // Location
          Text('Location', style: TextStyle(fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedLocation,
            style: TextStyle(color: Colors.black),
            dropdownColor: Colors.white,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
            items: Hive.box<Location>('locations').values.map((location) {  // ← Ambil dari Hive
              return DropdownMenuItem(
                value: location.name,  // ← Pakai location.name
                child: Text(location.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedLocation = value!;
              });
            },
          ),
          SizedBox(height: 20),

          // Stock Quantity
          Text('Stock Quantity', style: TextStyle(fontWeight: FontWeight.w500)),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  setState(() {
                    if (_quantity > 1) _quantity--;
                  });
                },
                icon: Icon(Icons.remove_circle_outline),
                iconSize: 32,
                color: Color(0xFF5B7FC7),
              ),
              SizedBox(width: 20),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('$_quantity', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,color: Colors.black,)),
              ),
              SizedBox(width: 20),
              IconButton(
                onPressed: () {
                  setState(() {
                    _quantity++;
                  });
                },
                icon: Icon(Icons.add_circle_outline),
                iconSize: 32,
                color: Color(0xFF5B7FC7),
              ),
            ],
          ),
          SizedBox(height: 40),

          // Save and Delete Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _updateItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF5B7FC7),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _deleteItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}