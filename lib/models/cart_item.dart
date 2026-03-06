import 'flower.dart';

class CartItem {
  final Flower flower;
  int quantity;

  CartItem({
    required this.flower,
    this.quantity = 1,
  });

  // Tổng giá của item này
  double get totalPrice => flower.price * quantity;

  // Tăng số lượng
  void increment() {
    quantity++;
  }

  // Giảm số lượng
  void decrement() {
    if (quantity > 1) {
      quantity--;
    }
  }

  // Copy với quantity mới
  CartItem copyWith({int? quantity}) {
    return CartItem(
      flower: flower,
      quantity: quantity ?? this.quantity,
    );
  }

  // Convert to JSON (cho persistence nếu cần)
  Map<String, dynamic> toJson() {
    return {
      'flowerId': flower.id,
      'quantity': quantity,
    };
  }

  // Create from JSON
  factory CartItem.fromJson(Map<String, dynamic> json, Flower flower) {
    return CartItem(
      flower: flower,
      quantity: json['quantity'] ?? 1,
    );
  }
}
