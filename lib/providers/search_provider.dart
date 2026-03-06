import 'package:flutter/material.dart';
import '../models/flower.dart';

class SearchProvider with ChangeNotifier {
  String _searchQuery = '';
  List<Flower> _allFlowers = [];
  List<Flower> _filteredFlowers = [];

  // Getters
  String get searchQuery => _searchQuery;
  List<Flower> get allFlowers => _allFlowers; // Thêm getter allFlowers
  List<Flower> get filteredFlowers => _filteredFlowers;
  bool get hasSearch => _searchQuery.isNotEmpty;

  // Set danh sách tất cả hoa
  void setAllFlowers(List<Flower> flowers) {
    _allFlowers = flowers;
    _filterFlowers();
    debugPrint('Set ${flowers.length} flowers for search');
  }

  // Cập nhật search query
  void updateSearchQuery(String query) {
    _searchQuery = query.toLowerCase().trim();
    _filterFlowers();
    debugPrint('Search query updated: "$_searchQuery"');
  }

  // Lọc danh sách hoa
  void _filterFlowers() {
    if (_searchQuery.isEmpty) {
      _filteredFlowers = List.from(_allFlowers);
    } else {
      _filteredFlowers = _allFlowers.where((flower) {
        return flower.name.toLowerCase().contains(_searchQuery) ||
               flower.description.toLowerCase().contains(_searchQuery) ||
               flower.advantages.any((adv) => adv.toLowerCase().contains(_searchQuery)) ||
               flower.disadvantages.any((dis) => dis.toLowerCase().contains(_searchQuery));
      }).toList();
    }
    notifyListeners();
    debugPrint('Filtered ${_filteredFlowers.length} flowers from ${_allFlowers.length} total');
  }

  // Xóa search
  void clearSearch() {
    _searchQuery = '';
    _filteredFlowers = List.from(_allFlowers);
    notifyListeners();
    debugPrint('Search cleared');
  }

  // Kiểm tra có kết quả search không
  bool get hasResults => _filteredFlowers.isNotEmpty;

  // Lấy số lượng kết quả
  int get resultCount => _filteredFlowers.length;

  // Lấy thông tin search
  Map<String, dynamic> get searchInfo => {
    'query': _searchQuery,
    'resultCount': resultCount,
    'totalCount': _allFlowers.length,
    'hasResults': hasResults,
  };
}
