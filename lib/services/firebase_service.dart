import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/flower.dart';
import '../models/cart_item.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionPath = 'BanHoa';
  final String ordersCollectionPath = 'Đã Mua';

  // Debug Firebase connection
  Future<bool> testConnection() async {
    try {
      await _firestore.collection(collectionPath).limit(1).get(const GetOptions(source: Source.server));
      return true;
    } catch (e) {
      return false;
    }
  }

  // Lấy tất cả hoa từ collection "BanHoa"
  Future<List<Flower>> getFlowers() async {
    try {
      // Ép buộc lấy từ server và đặt timeout 5 giây để hiện lỗi ngay khi mất mạng
      QuerySnapshot snapshot = await _firestore
          .collection(collectionPath)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Flower.fromJson(data);
      }).toList();
    } catch (e) {
      // Khi mất mạng hoặc quá 5s, catch sẽ bắt được lỗi và đẩy ra ngoài
      throw Exception('Không có kết nối mạng hoặc lỗi server: $e');
    }
  }

  // Lấy lịch sử đơn hàng từ collection "Đã Mua"
  Future<List<Map<String, dynamic>>> getOrders() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(ordersCollectionPath)
          .orderBy('purchaseDate', descending: true)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));
          
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Lỗi khi tải lịch sử đơn hàng: $e');
    }
  }

  // Thêm hoa mới
  Future<void> addFlower(Flower flower) async {
    try {
      await _firestore.collection(collectionPath).add(flower.toJson()).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception('Lỗi khi thêm hoa: $e');
    }
  }

  // Cập nhật thông tin hoa
  Future<void> updateFlower(String id, Flower flower) async {
    try {
      await _firestore.collection(collectionPath).doc(id).update(flower.toJson()).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception('Lỗi khi cập nhật hoa: $e');
    }
  }

  // Xóa hoa
  Future<void> deleteFlower(String id) async {
    try {
      await _firestore.collection(collectionPath).doc(id).delete().timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception('Lỗi khi xóa hoa: $e');
    }
  }

  // Lấy hoa theo ID
  Future<Flower?> getFlowerById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(collectionPath)
          .doc(id)
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return Flower.fromJson(data);
      }
      return null;
    } catch (e) {
      throw Exception('Lỗi khi lấy thông tin hoa: $e');
    }
  }

  // Lưu đơn hàng vào collection "Đã Mua"
  Future<void> saveOrder(List<CartItem> items, double totalAmount) async {
    try {
      await _firestore.collection(ordersCollectionPath).add({
        'items': items.map((item) => {
          'flowerId': item.flower.id,
          'flowerName': item.flower.name,
          'price': item.flower.price,
          'quantity': item.quantity,
          'imageUrl': item.flower.imageUrl,
        }).toList(),
        'totalAmount': totalAmount,
        'purchaseDate': FieldValue.serverTimestamp(),
        'status': 'Thành công',
      }).timeout(const Duration(seconds: 5));
    } catch (e) {
      throw Exception('Không thể lưu đơn hàng: $e');
    }
  }
}
