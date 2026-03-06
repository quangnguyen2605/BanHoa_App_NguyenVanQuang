import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/search_provider.dart';
import '../models/flower.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          // Lấy dữ liệu từ CartProvider
          final cartItems = cart.cartItems;
          
          return Consumer<SearchProvider>(
            builder: (context, search, child) {
              final allFlowers = search.allFlowers;
              
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tổng quan
                    _buildOverviewCard(
                      title: 'Tổng quan',
                      items: [
                        _buildStatItem('Tổng số hoa', '${allFlowers.length}', Icons.local_florist, Colors.blue),
                        _buildStatItem('Sản phẩm trong giỏ', '${cart.totalQuantity}', Icons.shopping_cart, Colors.green),
                        _buildStatItem('Tổng tiền giỏ', cart.formattedTotalPrice, Icons.payments, Colors.orange),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Thống kê giỏ hàng
                    _buildCartStats(cartItems),
                    
                    const SizedBox(height: 16),
                    
                    // Thống kê tìm kiếm
                    _buildSearchStats(search),
                    
                    const SizedBox(height: 16),
                    
                    // Top sản phẩm
                    _buildTopProducts(allFlowers),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOverviewCard({required String title, required List<Widget> items}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.pinkAccent,
              ),
            ),
            const SizedBox(height: 12),
            ...items,
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartStats(List<dynamic> cartItems) {
    if (cartItems.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.shopping_cart_outlined, color: Colors.grey[400]),
              const SizedBox(width: 12),
              Text(
                'Giỏ hàng trống',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Nhóm sản phẩm theo giá
    final expensiveItems = cartItems.where((item) => item.flower.price >= 150000).toList();
    final mediumItems = cartItems.where((item) => item.flower.price >= 80000 && item.flower.price < 150000).toList();
    final cheapItems = cartItems.where((item) => item.flower.price < 80000).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chi tiết giỏ hàng',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.pinkAccent,
              ),
            ),
            const SizedBox(height: 12),
            _buildPriceCategory('Cao (≥150k)', expensiveItems, Colors.red),
            _buildPriceCategory('Trung (80k-150k)', mediumItems, Colors.orange),
            _buildPriceCategory('Thấp (<80k)', cheapItems, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCategory(String label, List<dynamic> items, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${items.length} sản phẩm',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchStats(SearchProvider search) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Thống kê tìm kiếm',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.pinkAccent,
              ),
            ),
            const SizedBox(height: 12),
            _buildStatItem(
              'Từ khóa tìm kiếm',
              search.searchQuery.isEmpty ? 'Chưa tìm' : '"${search.searchQuery}"',
              Icons.search,
              Colors.blue,
            ),
            _buildStatItem(
              'Số kết quả',
              '${search.resultCount}',
              Icons.list,
              Colors.green,
            ),
            if (search.hasSearch) ...[
              _buildStatItem(
                'Tỷ lệ tìm thấy',
                '${((search.resultCount / search.allFlowers.length) * 100).toStringAsFixed(1)}%',
                Icons.percent,
                Colors.orange,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopProducts(List<Flower> allFlowers) {
    if (allFlowers.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.inventory_2_outlined, color: Colors.grey[400]),
              const SizedBox(width: 12),
              Text(
                'Chưa có sản phẩm nào',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Sắp xếp theo giá giảm dần
    final sortedFlowers = List<Flower>.from(allFlowers)
      ..sort((a, b) => b.price.compareTo(a.price));

    // Lấy top 5 sản phẩm đắt nhất
    final topExpensive = sortedFlowers.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top 5 sản phẩm đắt nhất',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.pinkAccent,
              ),
            ),
            const SizedBox(height: 12),
            ...topExpensive.asMap().entries.map((entry) {
              final index = entry.key;
              final flower = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Text(
                      '${index + 1}.',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.pinkAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        flower.name,
                        style: const TextStyle(fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${flower.price.toStringAsFixed(0)}₫',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
