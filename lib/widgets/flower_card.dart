import 'package:flutter/material.dart';
import '../models/flower.dart';
import '../screens/flower_form_screen.dart';
import '../screens/flower_detail_screen.dart';
import '../services/database_service.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';

class FlowerCard extends StatelessWidget {
  final Flower flower;
  final VoidCallback? onRefresh;

  const FlowerCard({super.key, required this.flower, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => FlowerDetailScreen(flower: flower),
          ),
        );
      },
      child: Card(
        elevation: 3,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Giảm khoảng trắng thừa
          children: [
            // Phần ảnh: Chất lượng cao
            AspectRatio(
              aspectRatio: 1.2,
              child: Image.network(
                flower.imageUrl,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                cacheWidth: 800, // Tối ưu cache để ảnh nét hơn
                isAntiAlias: true,
                errorBuilder: (context, error, stackTrace) =>
                    const Center(child: Icon(Icons.broken_image, size: 40, color: Colors.grey)),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                },
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tên và Giá - Xử lý tràn ngang triệt để
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          flower.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '₫${flower.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.pinkAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  
                  // Mô tả
                  Text(
                    flower.description,
                    style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 4),

                  // Ưu điểm
                  if (flower.advantages.isNotEmpty)
                    Text(
                      'Ưu: ${flower.advantages.join(", ")}',
                      style: const TextStyle(fontSize: 9, color: Colors.green),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  // Nhược điểm
                  if (flower.disadvantages.isNotEmpty)
                    Text(
                      'Nhược: ${flower.disadvantages.join(", ")}',
                      style: const TextStyle(fontSize: 9, color: Colors.redAccent),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  
                  const SizedBox(height: 6),

                  // Hàng nút điều khiển - Xử lý tràn ngang triệt để với Flexible và FittedBox
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Nút Mua co giãn theo chiều ngang
                      Flexible(
                        child: SizedBox(
                          height: 26,
                          child: ElevatedButton(
                            onPressed: () {
                              Provider.of<CartProvider>(context, listen: false).addToCart(flower);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Đã thêm ${flower.name}'), duration: const Duration(seconds: 1)),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pinkAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              elevation: 0,
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Mua', style: TextStyle(fontSize: 10)),
                            ),
                          ),
                        ),
                      ),
                      // Nhóm icon sửa/xóa thu gọn tối đa
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(2),
                            icon: const Icon(Icons.edit_note, color: Colors.blue, size: 18),
                            onPressed: () async {
                              final result = await Navigator.of(context).push(
                                MaterialPageRoute(builder: (context) => FlowerFormScreen(flower: flower)),
                              );
                              if (result == true && onRefresh != null) onRefresh!();
                            },
                          ),
                          IconButton(
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(2),
                            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                            onPressed: () => _showDeleteDialog(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa sản phẩm?', style: TextStyle(fontSize: 16)),
        content: Text('Bạn muốn xóa "${flower.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              try {
                await DatabaseService().deleteFlower(flower.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  if (onRefresh != null) onRefresh!();
                }
              } catch (e) {
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
