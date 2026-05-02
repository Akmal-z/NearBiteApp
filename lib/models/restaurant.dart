import 'food.dart';

class Restaurant {
  final String id;
  final String name;
  final String category;
  final List<Food> menu;

  Restaurant({
    required this.id,
    required this.name,
    required this.category,
    required this.menu,
  });
}