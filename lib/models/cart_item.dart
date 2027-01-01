class CartItem {
  final int id;
  final String title;
  final double price;
  final String image;
  final int quantity;

  CartItem withQuantity(int value) => CartItem(
    id: id,
    title: title,
    price: price,
    image: image,
    quantity: value,
  );

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.quantity = 1,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      image: json['image'] ?? '',
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'image': image,
      'quantity': quantity,
    };
  }

  double get totalPrice => price * quantity;
}
