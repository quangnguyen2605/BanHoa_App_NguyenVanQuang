import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/flower.dart';

class ApiService {
  // Sử dụng một mock API thực tế để lấy dữ liệu hoa
  static const String apiUrl = 'https://6529606d55b137ddc73ef339.mockapi.io/api/v1/flowers';

  Future<List<Flower>> fetchFlowers() async {
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => Flower.fromJson(item)).toList();
      } else {
        throw Exception('Không thể tải dữ liệu: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối: $e');
    }
  }
}
