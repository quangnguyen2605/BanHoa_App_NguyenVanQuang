import '../models/flower.dart';

class MockFirebaseService {
  // Dữ liệu mẫu để test UI
  static List<Flower> getMockFlowers() {
    return [
      Flower(
        id: '1',
        name: 'Hoa Hồng',
        description: 'Loại hoa tượng trưng cho tình yêu và sự lãng mạn',
        imageUrl: 'https://images.unsplash.com/photo-1518709595079-4c540c8c6589?w=300',
        price: 150000,
        advantages: ['Đẹp', 'Bền lâu', 'Mùi thơm ngát'],
        disadvantages: ['Giá cao', 'Cần chăm sóc kỹ'],
      ),
      Flower(
        id: '2',
        name: 'Hoa Tulip',
        description: 'Loại hoa sang trọng thường dùng trong các dịp đặc biệt',
        imageUrl: 'https://images.unsplash.com/photo-1561181287-f2ccc4ffb4cc?w=300',
        price: 200000,
        advantages: ['Sang trọng', 'Màu sắc đa dạng', 'Đẹp mắt'],
        disadvantages: ['Dễ héo', 'Giá đắt'],
      ),
      Flower(
        id: '3',
        name: 'Hoa Cẩm Chướng',
        description: 'Loại hoa phổ biến với nhiều màu sắc tươi tắn',
        imageUrl: 'https://images.unsplash.com/photo-1596437681803-72c6c1a91d87?w=300',
        price: 80000,
        advantages: ['Giá rẻ', 'Bền', 'Màu sắc đẹp'],
        disadvantages: ['Mùi không thơm', 'Thường xuyên'],
      ),
    ];
  }

  Future<List<Flower>> getFlowers() async {
    // Giả lập delay network
    await Future.delayed(const Duration(seconds: 1));
    return getMockFlowers();
  }

  Future<void> addFlower(Flower flower) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock implementation
    print('Added flower: ${flower.name}');
  }

  Future<void> updateFlower(String id, Flower flower) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock implementation
    print('Updated flower: ${flower.name}');
  }

  Future<void> deleteFlower(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    // Mock implementation
    print('Deleted flower with id: $id');
  }

  Future<Flower?> getFlowerById(String id) async {
    await Future.delayed(const Duration(seconds: 1));
    final flowers = getMockFlowers();
    try {
      return flowers.firstWhere((flower) => flower.id == id);
    } catch (e) {
      return null;
    }
  }
}
