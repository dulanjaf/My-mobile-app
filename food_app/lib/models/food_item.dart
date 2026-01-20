class FoodItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String? imagePath;
  final String category;
  final double rating;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    this.imagePath,
    required this.category,
    required this.rating,
  });
}

class CartItem {
  final FoodItem foodItem;
  int quantity;

  CartItem({required this.foodItem, this.quantity = 1});

  double get totalPrice => foodItem.price * quantity;
}
