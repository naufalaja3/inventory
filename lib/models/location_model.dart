import 'package:hive/hive.dart';

part 'location_model.g.dart';

@HiveType(typeId: 2)
class Location extends HiveObject {
  @HiveField(0)
  String name;

  Location({required this.name});
}