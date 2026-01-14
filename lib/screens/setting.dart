import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/theme.dart';
import 'manage_category.dart';
import 'manage_location.dart';
import 'inventory_screen.dart';
import 'item_statistic.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Setting'),
        centerTitle: true,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Dark Mode Toggle
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              title: Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text('Enable dark theme'),
              secondary: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: Color(0xFF5B7FC7),
              ),
              value: themeProvider.isDarkMode,
              activeThumbColor: Color(0xFF5B7FC7),
              onChanged: (value) {
                themeProvider.toggleTheme();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(value ? 'Dark mode enabled' : 'Dark mode disabled'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
          
          SizedBox(height: 12),

          // Manage Categories
          _buildSettingTile(
            context,
            icon: Icons.category,
            title: 'Manage Categories',
            subtitle: 'Add, edit or delete categories',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageCategoriesScreen()),
              );
            },
          ),

          // Manage Locations
          _buildSettingTile(
            context,
            icon: Icons.location_on,
            title: 'Manage Locations',
            subtitle: 'Add, edit or delete locations',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ManageLocationsScreen()),
              );
            },
          ),

          SizedBox(height: 12),

          // About
          _buildSettingTile(
            context,
            icon: Icons.info,
            title: 'About',
            subtitle: 'App version & information',
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: Text('About App'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inventory_2, size: 64, color: Color(0xFF5B7FC7)),
                      SizedBox(height: 16),
                      Text('Inventory Management', 
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      SizedBox(height: 8),
                      Text('Version 1.0.0', style: TextStyle(color: Colors.grey)),
                      SizedBox(height: 16),
                      Text('Aplikasi inventaris barang untuk tugas Pemrograman Perangkat Bergerak', 
                        textAlign: TextAlign.center),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        selectedItemColor: Color(0xFF5B7FC7),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Inventory'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => InventoryScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ItemStatisticScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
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
          child: Icon(icon, color: Color(0xFF5B7FC7)),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: subtitle != null ? Text(subtitle, style: TextStyle(fontSize: 12)) : null,
        trailing: Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}