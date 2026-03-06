class Flower {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final List<String> advantages;
  final List<String> disadvantages;

  Flower({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.advantages,
    required this.disadvantages,
  });

  factory Flower.fromJson(Map<String, dynamic> json) {
    // Xử lý an toàn cho các trường dữ liệu
    return Flower(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Không tên',
      description: json['description']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString() ?? 'https://via.placeholder.com/150',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      advantages: _parseList(json['advantages']),
      disadvantages: _parseList(json['disadvantages']),
    );
  }

  static List<String> _parseList(dynamic data) {
    if (data == null) return [];
    if (data is List) {
      return data.map((e) => e.toString()).toList();
    }
    if (data is String) {
      return data.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'price': price,
      'advantages': advantages,
      'disadvantages': disadvantages,
    };
  }

  Flower copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    double? price,
    List<String>? advantages,
    List<String>? disadvantages,
  }) {
    return Flower(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      advantages: advantages ?? this.advantages,
      disadvantages: disadvantages ?? this.disadvantages,
    );
  }
}
