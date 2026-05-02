class DBHelper {
  static final List<Map<String, dynamic>> _orders = [];

  // INSERT ORDER
  static Future<void> insertOrder(Map<String, dynamic> order) async {
    _orders.insert(0, order);
  }

  // GET ORDERS
  static Future<List<Map<String, dynamic>>> getOrders() async {
    return _orders;
  }
}