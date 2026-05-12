import 'package:hive/hive.dart';

class CacheService {
  static Future<void> saveFoods(List foods) async {
    final box = await Hive.openBox('foodsBox');

    await box.put('foods', foods);
  }

  static Future<List> getFoods() async {
    final box = await Hive.openBox('foodsBox');

    return box.get('foods', defaultValue: []);
  }
}