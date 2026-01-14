import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/item_model.dart';
import 'models/category_model.dart';
import 'models/location_model.dart'; 
import 'provider/theme.dart';
import 'screens/inventory_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(ItemAdapter());
  Hive.registerAdapter(CategoryAdapter()); 
  Hive.registerAdapter(LocationAdapter()); 
  
  // Open Boxes
  await Hive.openBox<Item>('items');
  await Hive.openBox<Category>('categories'); 
  await Hive.openBox<Location>('locations'); 
  await Hive.openBox('settings');
  
  // Initialize default data jika box kosong
  await _initializeDefaultData();
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MyApp(),
    ),
  );
}


Future<void> _initializeDefaultData() async {
  final categoryBox = Hive.box<Category>('categories');
  final locationBox = Hive.box<Location>('locations');
  
  // Jika box kosong, tambahkan data default
  if (categoryBox.isEmpty) {
    await categoryBox.add(Category(name: 'Electronics'));
    await categoryBox.add(Category(name: 'Office'));
    await categoryBox.add(Category(name: 'Supplies'));
    await categoryBox.add(Category(name: 'Accessories'));
  }
  
  if (locationBox.isEmpty) {
    await locationBox.add(Location(name: 'Storage Room'));
    await locationBox.add(Location(name: 'Main Office'));
    await locationBox.add(Location(name: 'Warehouse'));
    await locationBox.add(Location(name: 'Lab'));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Inventory App',
          debugShowCheckedModeBanner: false,
          theme: themeProvider.themeData,
          home: InventoryScreen(),
        );
      },
    );
  }
}