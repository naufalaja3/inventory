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
          
          // Hitung jumlah item per kategori
          Map<String, int> categoryCount = {};
          for (var item in items) {
            categoryCount[item.category] = (categoryCount[item.category] ?? 0) + 1;
          }

          // Total items
          int totalItems = items.length;

          // Jika tidak ada item
          if (totalItems == 0) {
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
                // Total Items Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2, size: 40, color: Color(0xFF5B7FC7)),
                        SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Items',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '$totalItems',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5B7FC7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24),

                // Pie Chart
                Text(
                  'Category Distribution',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),

                Container(
                  height: 300,
                  child: PieChart(
                    PieChartData(
                      sections: _buildPieChartSections(categoryCount, totalItems),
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
                    childAspectRatio: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: categoryCount.length,
                  itemBuilder: (context, index) {
                    final entry = categoryCount.entries.elementAt(index);
                    final percentage = (entry.value / totalItems * 100).toStringAsFixed(1);
                    final color = _getCategoryColor(entry.key);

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
                          SizedBox(height: 8),
                          Text(
                            '${entry.value} items ($percentage%)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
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

  // Fungsi untuk membuat section pie chart
  List<PieChartSectionData> _buildPieChartSections(
    Map<String, int> categoryCount,
    int totalItems,
  ) {
    int index = 0;
    return categoryCount.entries.map((entry) {
      final percentage = (entry.value / totalItems * 100);
      final color = _getCategoryColor(entry.key);
      
      index++;
      
      return PieChartSectionData(
        value: entry.value.toDouble(),
        title: '${percentage.toStringAsFixed(1)}%',
        color: color,
        radius: 100,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: _buildBadge(entry.key, entry.value),
        badgePositionPercentageOffset: 1.4,
      );
    }).toList();
  }

  // Widget badge untuk label kategori
  Widget _buildBadge(String category, int count) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            category,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            '$count items',
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi untuk mendapatkan warna kategori
  Color _getCategoryColor(String category) {
    // Cek dulu di map default
    if (categoryColors.containsKey(category)) {
      return categoryColors[category]!;
    }
    
    // Jika kategori custom, generate warna random tapi konsisten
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