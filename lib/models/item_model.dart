import 'package:hive/hive.dart';

part 'item_model.g.dart';

@HiveType(typeId: 0)
class Item extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String category;

  @HiveField(2)
  String location;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  String? id;

  @HiveField(5)
  String? imagePath;  

  Item({
    required this.name,
    required this.category,
    required this.location,
    required this.quantity,
    this.id,
    this.imagePath,  
  });
}