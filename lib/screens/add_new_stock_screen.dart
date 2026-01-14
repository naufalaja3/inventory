import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/item_model.dart';
import '../models/category_model.dart';
import '../models/location_model.dart';


class AddNewStockScreen extends StatefulWidget {
  const AddNewStockScreen({super.key});

  @override
  _AddNewStockScreenState createState() => _AddNewStockScreenState();
}

class _AddNewStockScreenState extends State<AddNewStockScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedCategory;
  String? _selectedLocation;
  int _quantity = 1;
  String? _imagePath;  
  final ImagePicker _picker = ImagePicker();  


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

  void _removeImage() {
    setState(() {
      _imagePath = null;
    });
  }

  void _saveItem() {
    if (_formKey.currentState!.validate() && 
        _selectedCategory != null && 
        _selectedLocation != null) {
      
      final newItem = Item(
        name: _nameController.text,
        category: _selectedCategory!,
        location: _selectedLocation!,
        quantity: _quantity,
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: _imagePath,  
      );

      Hive.box<Item>('items').add(newItem);
      
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Item added successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add New Stock'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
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
                    child: _imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(_imagePath!),
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(Icons.add_photo_alternate, size: 60, color: Colors.grey[400]),
                  ),
                  if (_imagePath != null)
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
                label: Text(_imagePath == null ? 'Add Photo' : 'Change Photo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF5B7FC7),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            SizedBox(height: 24),

            // Item Name
            Text('Item Name', style: TextStyle(fontWeight: FontWeight.w500)), // Label tetap putih
            SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              style: TextStyle(color: Colors.black), // TEXT HITAM di dalam field
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter item name';
                }
                return null;
              },
            ),
            SizedBox(height: 20),

            // Select Category
            Text('Select Category', style: TextStyle(fontWeight: FontWeight.w500)), // Label tetap putih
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
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              hint: Text('Select category', style: TextStyle(color: Colors.grey[600])),
              items: Hive.box<Category>('categories').values.map((category) {  //Ambil dari Hive
              return DropdownMenuItem(
                value: category.name,  
                child: Text(category.name),
              );
            }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a category';
                }
                return null;
              },
            ),
            SizedBox(height: 20),

            // Select Location
             Text('Select Location', style: TextStyle(fontWeight: FontWeight.w500)), 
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
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              hint: Text('Select location', style: TextStyle(color: Colors.grey[600])),
              items: Hive.box<Location>('locations').values.map((location) {  
              return DropdownMenuItem(
                value: location.name,  
                child: Text(location.name),
              );
            }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedLocation = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select a location';
                }
                return null;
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
                  child: Text(
                    '$_quantity',
                    style: TextStyle(
                      fontSize: 20, 
                      fontWeight: FontWeight.bold,
                      color: Colors.black, 
                    ),
                  ),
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


            // Save Button
            ElevatedButton(
              onPressed: _saveItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF5B7FC7),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}