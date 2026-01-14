import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category_model.dart';
import '../models/item_model.dart';

class ManageCategoriesScreen extends StatefulWidget {
  const ManageCategoriesScreen({super.key});

  @override
  _ManageCategoriesScreenState createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  void _addCategory() {
    TextEditingController controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Add Category'),
        content: TextField(
          controller: controller,
          style: TextStyle(color: Colors.black),
          decoration: InputDecoration(
            hintText: 'Category name',
            hintStyle: TextStyle(color: Colors.grey[600]),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final box = Hive.box<Category>('categories');
                await box.add(Category(name: controller.text));
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Category added successfully!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF5B7FC7),
              foregroundColor: Colors.white,
            ),
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _editCategory(Category category) {
    TextEditingController controller = TextEditingController(text: category.name);
    final String oldCategoryName = category.name; // Simpan nama lama
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              style: TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: 'Category name',
                hintStyle: TextStyle(color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              autofocus: true,
            ),
            SizedBox(height: 12),
            // Info berapa item yang akan terpengaruh
            FutureBuilder<int>(
              future: _countItemsByCategory(oldCategoryName),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data! > 0) {
                  return Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${snapshot.data} item(s) will be updated',
                            style: TextStyle(fontSize: 12, color: Colors.blue.shade900),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return SizedBox.shrink();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final newCategoryName = controller.text;
                
                // UPDATE SEMUA ITEM YANG PAKAI KATEGORI INI
                await _updateItemsCategory(oldCategoryName, newCategoryName);
                
                // UPDATE KATEGORI
                category.name = newCategoryName;
                await category.save();
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Category and items updated successfully!')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF5B7FC7),
              foregroundColor: Colors.white,
            ),
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  void _deleteCategory(Category category) {
    final String categoryName = category.name;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Category'),
        content: FutureBuilder<int>(
          future: _countItemsByCategory(categoryName),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Checking items...'),
                ],
              );
            }
            
            final itemCount = snapshot.data ?? 0;
            
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Are you sure you want to delete "$categoryName"?'),
                SizedBox(height: 12),
                if (itemCount > 0)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.red),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '$itemCount item(s) with this category will also be deleted!',
                            style: TextStyle(
                              color: Colors.red.shade900,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // HAPUS SEMUA ITEM YANG PAKAI KATEGORI INI
              await _deleteItemsByCategory(categoryName);
              
              // HAPUS KATEGORI
              await category.delete();
              
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Category and related items deleted successfully!')),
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

  // FUNGSI HELPER - Hitung berapa item dengan kategori tertentu
  Future<int> _countItemsByCategory(String categoryName) async {
    final itemBox = Hive.box<Item>('items');
    return itemBox.values.where((item) => item.category == categoryName).length;
  }

  // FUNGSI HELPER - Update semua item yang pakai kategori lama
  Future<void> _updateItemsCategory(String oldName, String newName) async {
    final itemBox = Hive.box<Item>('items');
    final itemsToUpdate = itemBox.values.where((item) => item.category == oldName).toList();
    
    for (var item in itemsToUpdate) {
      item.category = newName;
      await item.save();
    }
  }

  // FUNGSI HELPER - Hapus semua item yang pakai kategori ini
  Future<void> _deleteItemsByCategory(String categoryName) async {
    final itemBox = Hive.box<Item>('items');
    final itemsToDelete = itemBox.values.where((item) => item.category == categoryName).toList();
    
    for (var item in itemsToDelete) {
      await item.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Categories'),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Category>('categories').listenable(),
        builder: (context, Box<Category> box, _) {
          final categories = box.values.toList();
          
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No categories yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Color(0xFFE8EEF7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.category, color: Color(0xFF5B7FC7)),
                  ),
                  title: Text(category.name, style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: FutureBuilder<int>(
                    future: _countItemsByCategory(category.name),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final count = snapshot.data!;
                        return Text(
                          count == 0 ? 'No items' : '$count item${count > 1 ? 's' : ''}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        );
                      }
                      return SizedBox.shrink();
                    },
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Color(0xFF5B7FC7)),
                        onPressed: () => _editCategory(category),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteCategory(category),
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
        onPressed: _addCategory,
        backgroundColor: Color(0xFF5B7FC7),
        child: Icon(Icons.add),
      ),
    );
  }
}