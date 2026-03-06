import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import '../services/firebase_service.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Giỏ hàng'),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.itemCount == 0) {
            return _buildEmptyCart(context);
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.cartItems.length,
                  itemBuilder: (context, index) {
                    final cartItem = cart.cartItems[index];
                    return _buildCartItem(context, cartItem, cart);
                  },
                ),
              ),
              _buildCartSummary(context, cart),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text('Giỏ hàng trống', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tiếp tục mua sắm'),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartItem cartItem, CartProvider cart) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Image.network(cartItem.flower.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
        title: Text(cartItem.flower.name),
        subtitle: Text('${cartItem.quantity} x ${cartItem.flower.price.toStringAsFixed(0)}₫'),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => cart.removeFromCart(cartItem.flower.id),
        ),
      ),
    );
  }

  Widget _buildCartSummary(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tổng cộng:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(cart.formattedTotalPrice, style: const TextStyle(fontSize: 20, color: Colors.pinkAccent)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showCheckoutDialog(context, cart),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent, foregroundColor: Colors.white),
              child: const Text('THANH TOÁN'),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận thanh toán'),
        content: Text('Tổng tiền: ${cart.formattedTotalPrice}\nĐơn hàng sẽ được lưu vào hệ thống.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () async {
              try {
                // Gọi service lưu vào Firebase collection "Đã Mua"
                final firebaseService = FirebaseService();
                await firebaseService.saveOrder(cart.cartItems, cart.totalPrice);

                cart.clearCart();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ Thanh toán thành công và đã lưu đơn hàng!'), backgroundColor: Colors.green),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context); // Đóng dialog lỗi
                  _showRetryDialog(context, cart, e); // Hiển thị dialog với nút retry
                }
              }
            },
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }

  void _showRetryDialog(BuildContext context, CartProvider cart, dynamic error) {
    showDialog(
      context: context,
      barrierDismissible: false, // Không cho đóng dialog bằng cách tap bên ngoài
      builder: (context) => AlertDialog(
        title: const Text('Lỗi thanh toán'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Không thể hoàn tất thanh toán: $error'),
            const SizedBox(height: 16),
            const Text('Vui lòng kiểm tra kết nối mạng và thử lại.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context); // Đóng dialog retry
              await _retryPayment(context, cart);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pinkAccent,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _retryPayment(BuildContext context, CartProvider cart) async {
    // Hiển thị dialog processing
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('Đang xử lý thanh toán...'),
          ],
        ),
      ),
    );

    try {
      final firebaseService = FirebaseService();
      await firebaseService.saveOrder(cart.cartItems, cart.totalPrice);

      cart.clearCart();
      if (context.mounted) {
        Navigator.pop(context); // Đóng dialog processing
        Navigator.pop(context); // Đóng dialog checkout
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Thanh toán thành công và đã lưu đơn hàng!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Đóng dialog processing
        _showRetryDialog(context, cart, e); // Hiển thị lại dialog retry
      }
    }
  }
}
