import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/flower.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _cartItems = [];

  // Getter cho cart items
  List<CartItem> get cartItems => _cartItems;

  // Tổng số lượng items trong giỏ
  int get itemCount => _cartItems.length;

  // Tổng số lượng sản phẩm (cộng dồn quantity)
  int get totalQuantity => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  // Tổng giá trị giỏ hàng
  double get totalPrice => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Định dạng tổng giá tiền
  String get formattedTotalPrice => '₫${totalPrice.toStringAsFixed(0)}';

  // Thêm sản phẩm vào giỏ
  void addToCart(Flower flower) {
    // Kiểm tra xem sản phẩm đã có trong giỏ chưa
    final existingIndex = _cartItems.indexWhere((item) => item.flower.id == flower.id);

    if (existingIndex >= 0) {
      // Nếu có rồi, tăng quantity
      _cartItems[existingIndex].increment();
    } else {
      // Nếu chưa có, thêm mới
      _cartItems.add(CartItem(flower: flower));
    }

    notifyListeners();
    debugPrint('Added ${flower.name} to cart. Total items: $totalQuantity');
  }

  // Xóa sản phẩm khỏi giỏ
  void removeFromCart(String flowerId) {
    _cartItems.removeWhere((item) => item.flower.id == flowerId);
    notifyListeners();
    debugPrint('Removed item from cart. Total items: $totalQuantity');
  }

  // Giảm số lượng sản phẩm
  void decreaseQuantity(String flowerId) {
    final index = _cartItems.indexWhere((item) => item.flower.id == flowerId);
    if (index >= 0) {
      if (_cartItems[index].quantity > 1) {
        _cartItems[index].decrement();
      } else {
        // Nếu quantity = 1 thì xóa luôn
        removeFromCart(flowerId);
        return;
      }
      notifyListeners();
    }
  }

  // Tăng số lượng sản phẩm
  void increaseQuantity(String flowerId) {
    final index = _cartItems.indexWhere((item) => item.flower.id == flowerId);
    if (index >= 0) {
      _cartItems[index].increment();
      notifyListeners();
    }
  }

  // Cập nhật số lượng sản phẩm
  void updateQuantity(String flowerId, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(flowerId);
      return;
    }

    final index = _cartItems.indexWhere((item) => item.flower.id == flowerId);
    if (index >= 0) {
      _cartItems[index] = _cartItems[index].copyWith(quantity: newQuantity);
      notifyListeners();
    }
  }

  // Kiểm tra sản phẩm có trong giỏ không
  bool isInCart(String flowerId) {
    return _cartItems.any((item) => item.flower.id == flowerId);
  }

  // Lấy số lượng của một sản phẩm trong giỏ
  int getQuantity(String flowerId) {
    final item = _cartItems.firstWhere(
      (item) => item.flower.id == flowerId,
      orElse: () => CartItem(flower: Flower(id: '', name: '', description: '', imageUrl: '', price: 0, advantages: [], disadvantages: [])),
    );
    return item.quantity;
  }

  // Xóa toàn bộ giỏ hàng
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
    debugPrint('Cart cleared');
  }
}
