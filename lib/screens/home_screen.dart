import 'package:flutter/material.dart';
import '../models/flower.dart';
import '../services/database_service.dart';
import '../services/firebase_service.dart'; 
import '../widgets/flower_card.dart';
import '../widgets/app_background.dart';
import 'cart_screen.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/search_provider.dart';
import 'search_screen.dart';
import 'statistics_screen.dart';
import 'flower_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _databaseService = DatabaseService();
  late Future<List<Flower>> _flowerFuture;

  @override
  void initState() {
    super.initState();
    _testFirebaseConnection();
    _loadFlowers();
  }

  Future<void> _testFirebaseConnection() async {
    print('Testing Firebase connection...');
    try {
      if (DatabaseService.useFirebase) {
        // Import FirebaseService để test
        final firebaseService = FirebaseService();
        final connected = await firebaseService.testConnection();
        if (connected) {
          print('✅ Firebase connection successful');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Kết nối Firebase thành công!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          print('❌ Firebase connection failed');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ Lỗi kết nối Firebase. Kiểm tra Firestore Rules!'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      print('Firebase test error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Lỗi Firebase: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 10),
          ),
        );
      }
    }
  }

  void _loadFlowers() {
    setState(() {
      _flowerFuture = _databaseService.getFlowers();
    });
    
    // Load flowers vào SearchProvider
    _flowerFuture.then((flowers) {
      if (flowers.isNotEmpty) {
        Provider.of<SearchProvider>(context, listen: false).setAllFlowers(flowers);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          toolbarHeight: 80, // Tăng chiều cao AppBar để chứa 2 dòng
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cửa hàng hoa',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                'TH3 - Nguyễn Văn Quang - 2351160542',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              ),
            ],
          ),
          backgroundColor: Colors.pinkAccent,
          foregroundColor: Colors.white,
          actions: [
            // Reload button
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadFlowers,
              tooltip: 'Tải lại trang',
            ),
            // Search button
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const SearchScreen(),
                  ),
                );
              },
              tooltip: 'Tìm kiếm',
            ),
            // Cart icon
            Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shopping_cart),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const CartScreen(),
                          ),
                        );
                      },
                      tooltip: 'Giỏ hàng',
                    ),
                    if (cart.itemCount > 0)
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            '${cart.totalQuantity}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        body: FutureBuilder<List<Flower>>(
          future: _flowerFuture,
          builder: (context, snapshot) {
            // 1. Trạng thái Đang tải (Loading)
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.pinkAccent),
                    SizedBox(height: 16),
                    Text('Đang tải dữ liệu...'),
                  ],
                ),
              );
            }

            // 3. Trạng thái Lỗi (Error UI & Retry)
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 60),
                      const SizedBox(height: 16),
                      Text(
                        'Lỗi: ${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _loadFlowers,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Thử lại'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // 2. Trạng thái Thành công (Success)
            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              final flowers = snapshot.data!;
              return RefreshIndicator(
                onRefresh: () async {
                  _loadFlowers();
                },
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.58,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: flowers.length,
                  itemBuilder: (context, index) {
                    return FlowerCard(
                      flower: flowers[index],
                      onRefresh: _loadFlowers,
                    );
                  },
                ),
              );
            } else if (snapshot.hasData && snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_florist_outlined, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text('Không có dữ liệu hoa.'),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _addFlower,
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm hoa đầu tiên'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pinkAccent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton.icon(
                      onPressed: _loadFlowers,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tải lại trang'),
                    ),
                  ],
                ),
              );
            }

            return const Center(child: Text('Chưa có dữ liệu.'));
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _addFlower,
          backgroundColor: Colors.pinkAccent,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
          tooltip: 'Thêm hoa',
        ),
      ),
    );
  }

  void _addFlower() async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const FlowerFormScreen(),
      ),
    );
    if (result == true) {
      _loadFlowers();
    }
  }
}
