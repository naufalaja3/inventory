// FILE: lib/screens/item_statistic_screen.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/item_model.dart';
import '../models/category_model.dart';
import 'inventory_screen.dart';
import 'setting.dart';

class ItemStatisticScreen extends StatelessWidget {
  // Warna untuk setiap kategori
  final Map<String, Color> categoryColors = {
    'Electronics': Color(0xFF5B7FC7),
    'Office': Color(0xFFE57373),
    'Supplies': Color(0xFFFFB74D),
    'Accessories': Color(0xFF9575CD),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Item Statistic'),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Item>('items').listenable(),
        builder: (context, Box<Item> box, _) {
          final items = box.values.toList();
          
          // PERUBAHAN: Hitung TOTAL QUANTITY per kategori (bukan jumlah item)
          Map<String, int> categoryQuantity = {};
          int totalItems = 0;
          
          for (var item in items) {
            categoryQuantity[item.category] = 
                (categoryQuantity[item.category] ?? 0) + item.quantity;
            totalItems += 1;
          }

          // Total quantity semua barang
          int totalQuantity = categoryQuantity.values.fold(0, (sum, qty) => sum + qty);

          // Jika tidak ada item
          if (totalQuantity == 0 || items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pie_chart_outline, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No data available',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add some items to see statistics',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // Total Items & Quantity Cards
                Row(
                  children: [
                    // Total Items Card
                    Expanded(
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(Icons.inventory_2, size: 32, color: Color(0xFF5B7FC7)),
                              SizedBox(height: 8),
                              Text(
                                'Total Items',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '$totalItems',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF5B7FC7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    
                    SizedBox(width: 12),
                    
                    // Total Quantity Card
                    Expanded(
                      child: Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Icon(Icons.shopping_cart, size: 32, color: Color(0xFF4CAF50)),
                              SizedBox(height: 8),
                              Text(
                                'Total Quantity',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                '$totalQuantity',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF4CAF50),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 24),

                // Pie Chart
                Text(
                  'Quantity Distribution',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'By Category',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 16),

                Container(
                  height: 300,
                  child: PieChart(
                    PieChartData(
                      sections: _buildPieChartSections(categoryQuantity, totalQuantity),
                      centerSpaceRadius: 60,
                      sectionsSpace: 2,
                      borderData: FlBorderData(show: false),
                      pieTouchData: PieTouchData(
                        touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24),

                // Legend & Details
                Text(
                  'Category Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),

                // Category Details Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: categoryQuantity.length,
                  itemBuilder: (context, index) {
                    final entry = categoryQuantity.entries.elementAt(index);
                    final percentage = (entry.value / totalQuantity * 100).toStringAsFixed(1);
                    final color = _getCategoryColor(entry.key);
                    
                    // Hitung jumlah item di kategori ini
                    final itemCount = items.where((item) => item.category == entry.key).length;

                    return Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            '$itemCount items',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                            ),
                          ),
                          SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${entry.value}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 4),
                              Padding(
                                padding: EdgeInsets.only(bottom: 3),
                                child: Text(
                                  'qty',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Text(
                            '$percentage%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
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
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => SettingScreen()),
            );
          }
        },
      ),
    );
  }

  // Fungsi untuk membuat section pie chart - DIUPDATE
  List<PieChartSectionData> _buildPieChartSections(
    Map<String, int> categoryQuantity,
    int totalQuantity,
  ) {
    return categoryQuantity.entries.map((entry) {
      final percentage = (entry.value / totalQuantity * 100);
      final color = _getCategoryColor(entry.key);
      
      return PieChartSectionData(
        value: entry.value.toDouble(), // PERUBAHAN: Pakai quantity bukan jumlah item
        title: '${entry.key}\n${percentage.toStringAsFixed(1)}%',
        color: color,
        radius: 100,
        titleStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          height: 1.2,
        ),
        titlePositionPercentageOffset: 0.55,
      );
    }).toList();
  }

  // Fungsi untuk mendapatkan warna kategori
  Color _getCategoryColor(String category) {
    if (categoryColors.containsKey(category)) {
      return categoryColors[category]!;
    }
    
    final hash = category.hashCode;
    final colors = [
      Color(0xFF5B7FC7), // Blue
      Color(0xFFE57373), // Red
      Color(0xFFFFB74D), // Orange
      Color(0xFF9575CD), // Purple
      Color(0xFF81C784), // Green
      Color(0xFF64B5F6), // Light Blue
      Color(0xFFFF8A65), // Deep Orange
      Color(0xFFBA68C8), // Pink
      Color(0xFFFFD54F), // Amber
      Color(0xFF4DB6AC), // Teal
    ];
    
    return colors[hash.abs() % colors.length];
  }
}