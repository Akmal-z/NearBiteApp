class Food {
  final String id;
  final String name;
  final double price;
  final int calories;
  final String imageUrl; // ✅ ADDED

  int quantity;

  Food({
    required this.id,
    required this.name,
    required this.price,
    required this.calories,
    required this.imageUrl, // ✅ ADDED
    this.quantity = 1,
  });

  Food copyWith({int? quantity}) {
    return Food(
      id: id,
      name: name,
      price: price,
      calories: calories,
      imageUrl: imageUrl, // ✅ ADDED
      quantity: quantity ?? this.quantity,
    );
  }
}