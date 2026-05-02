import 'package:flutter/material.dart';
import '../models/menu_model.dart';

class VendorProvider with ChangeNotifier {
  List<Menu> _menus = [];

  List<Menu> get menus => _menus;

  void addMenu(Menu menu) {
    _menus.add(menu);
    notifyListeners();
  }

  void updateMenu(String id, Menu newMenu) {
    final index = _menus.indexWhere((m) => m.id == id);
    if (index != -1) {
      _menus[index] = newMenu;
      notifyListeners();
    }
  }

  void deleteMenu(String id) {
    _menus.removeWhere((m) => m.id == id);
    notifyListeners();
  }
}