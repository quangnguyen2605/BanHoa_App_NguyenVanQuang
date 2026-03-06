import '../models/flower.dart';
import 'firebase_service.dart';
import 'mock_firebase_service.dart';

class DatabaseService {
  // Mặc định dùng Firebase.
  static bool useFirebase = true; 
  
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final MockFirebaseService _mockService = MockFirebaseService();
  
  dynamic get _activeService {
    if (useFirebase) {
      return _firebaseService;
    }
    return _mockService;
  }
  
  Future<List<Flower>> getFlowers() async {
    try {
      return await _activeService.getFlowers();
    } catch (e) {
      // Không tự động chuyển sang Mock nữa để hiển thị đúng giao diện Lỗi và nút Thử lại
      print('DatabaseService - Error fetching flowers: $e');
      rethrow; // Đẩy lỗi ra ngoài để HomeScreen bắt được
    }
  }
  
  Future<void> addFlower(Flower flower) async {
    return await _activeService.addFlower(flower);
  }
  
  Future<void> updateFlower(String id, Flower flower) async {
    return await _activeService.updateFlower(id, flower);
  }
  
  Future<void> deleteFlower(String id) async {
    return await _activeService.deleteFlower(id);
  }
  
  Future<Flower?> getFlowerById(String id) async {
    return await _activeService.getFlowerById(id);
  }
}
