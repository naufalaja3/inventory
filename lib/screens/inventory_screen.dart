import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/item_model.dart';
import '../models/category_model.dart';
import '../widgets/item_card.dart';
import 'add_new_stock_screen.dart';
import 'edit_stock_screen.dart';
import 'item_statistic.dart';
import 'setting.dart';
import '../services/pdf_service.dart';
import '../models/category_model.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  _InventoryScreenState createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  // Tambahkan fungsi ini di dalam class _InventoryScreenState

void _showPrintOptions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Print Options',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          
          // Print All Items
          ListTile(
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFFE8EEF7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.inventory_2, color: Color(0xFF5B7FC7)),
            ),
            title: Text('Print All Items'),
            subtitle: Text('Export all inventory items'),
            trailing: Icon(Icons.chevron_right),
            onTap: () async {
              Navigator.pop(context);
              final items = Hive.box<Item>('items').values.toList();
              
              if (items.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('No items to print')),
                );
                return;
              }
              
              await PdfService.printAllItems(items);
            },
          ),
          
          Divider(),
          
          // Print by Category
          ListTile(
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFFE8EEF7),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.category, color: Color(0xFF5B7FC7)),
            ),
            title: Text('Print by Category'),
            subtitle: Text('Export items by specific category'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              Navigator.pop(context);
              _showCategorySelection(context);
            },
          ),
          
          SizedBox(height: 16),
        ],
      ),
    ),
  );
}

void _showCategorySelection(BuildContext context) {
  final categories = Hive.box<Category>('categories').values.toList();
  
  if (categories.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No categories available')),
    );
    return;
  }
  
  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Category',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          
          ...categories.map((category) {
            final items = Hive.box<Item>('items')
                .values
                .where((item) => item.category == category.name)
                .toList();
            
            return ListTile(
              leading: Icon(Icons.folder, color: Color(0xFF5B7FC7)),
              title: Text(category.name),
              subtitle: Text('${items.length} items'),
              trailing: Icon(Icons.print),
              onTap: () async {
                Navigator.pop(context);
                
                if (items.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('No items in this category')),
                  );
                  return;
                }
                
                await PdfService.printByCategory(category.name, 
                    Hive.box<Item>('items').values.toList());
              },
            );
          }).toList(),
          
          SizedBox(height: 16),
        ],
      ),
    ),
  );
}
  String selectedCategory = 'All Items';
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Hive.box<Category>('categories').listenable().addListener(_checkSelectedCategory);
  }

  void _checkSelectedCategory() {
    if (selectedCategory != 'All Items') {
      final categoryExists = Hive.box<Category>('categories')
          .values
          .any((cat) => cat.name == selectedCategory);
      
      if (!categoryExists) {
        setState(() {
          selectedCategory = 'All Items';
        });
      }
    }
  }

  @override
  void dispose() {
    Hive.box<Category>('categories').listenable().removeListener(_checkSelectedCategory);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Exit App'),
            content: Text('Are you sure you want to exit?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text('Exit'),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Inventory', style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            // TAMBAHKAN TOMBOL PRINT DI SINI
            IconButton(
              icon: Icon(Icons.print),
              onPressed: () => _showPrintOptions(context),
              tooltip: 'Print Report',
            ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar
            Padding(
              padding: EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: Colors.black),
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search items...',
                  hintStyle: TextStyle(color: Colors.grey[600]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),

            // Category Filter 
            SizedBox(
              height: 50,
              child: ValueListenableBuilder(
                valueListenable: Hive.box<Category>('categories').listenable(),
                builder: (context, Box<Category> box, _) {
                  final categories = ['All Items', ...box.values.map((cat) => cat.name)];
                  
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      bool isSelected = selectedCategory == categories[index];
                      return Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(categories[index]),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedCategory = categories[index];
                            });
                          },
                          selectedColor: Color(0xFF5B7FC7),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            SizedBox(height: 16),

            // Items List
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: Hive.box<Item>('items').listenable(),
                builder: (context, Box<Item> box, _) {
                  var items = box.values.toList();

                  if (selectedCategory != 'All Items') {
                    items = items.where((item) => item.category == selectedCategory).toList();
                  }

                  if (searchQuery.isNotEmpty) {
                    items = items.where((item) => 
                      item.name.toLowerCase().contains(searchQuery)
                    ).toList();
                  }

                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No items found',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ItemCard(
                        item: item,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditStockScreen(item: item),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddNewStockScreen()),
            );
          },
          label: Text('Add Item'),
          icon: Icon(Icons.add),
          backgroundColor: Color(0xFF5B7FC7),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          selectedItemColor: Color(0xFF5B7FC7),
          unselectedItemColor: Colors.grey,
          items: [
            BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Inventory'),
            BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Stats'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
          ],
          onTap: (index) {
            if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ItemStatisticScreen()),
              );
            } else if (index == 2) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingScreen()),
              );
            }
          },
        ),
      ),
    );
  }
}