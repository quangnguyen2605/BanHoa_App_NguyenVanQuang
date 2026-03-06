import 'package:flutter/material.dart';
import '../models/flower.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class FlowerDetailScreen extends StatelessWidget {
  final Flower flower;

  const FlowerDetailScreen({super.key, required this.flower});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(flower.name),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh lớn sắc nét
            Image.network(
              flower.imageUrl,
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              cacheWidth: 1200,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start, // Tránh lệch dòng khi chữ dài
                    children: [
                      Expanded(
                        child: Text(
                          flower.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '₫${flower.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.pinkAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Mô tả sản phẩm',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    flower.description,
                    style: TextStyle(fontSize: 16, color: Colors.grey[800], height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  if (flower.advantages.isNotEmpty) ...[
                    const Text(
                      'Ưu điểm',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                    const SizedBox(height: 8),
                    ...flower.advantages.map((adv) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start, // Xử lý tràn khi ưu điểm dài
                            children: [
                              const Icon(Icons.check_circle, size: 20, color: Colors.green),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(adv, style: const TextStyle(fontSize: 16)),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 16),
                  ],
                  if (flower.disadvantages.isNotEmpty) ...[
                    const Text(
                      'Nhược điểm',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent),
                    ),
                    const SizedBox(height: 8),
                    ...flower.disadvantages.map((dis) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start, // Xử lý tràn khi nhược điểm dài
                            children: [
                              const Icon(Icons.remove_circle, size: 20, color: Colors.redAccent),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(dis, style: const TextStyle(fontSize: 16)),
                              ),
                            ],
                          ),
                        )),
                  ],
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5)),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            Provider.of<CartProvider>(context, listen: false).addToCart(flower);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Đã thêm ${flower.name} vào giỏ hàng')),
            );
          },
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('THÊM VÀO GIỎ HÀNG', style: TextStyle(fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pinkAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
