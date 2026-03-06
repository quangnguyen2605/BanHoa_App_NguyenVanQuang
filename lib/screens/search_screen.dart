import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/search_provider.dart';
import '../models/flower.dart';
import '../widgets/flower_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  
  // Các tiêu chí lọc
  double _maxPrice = 1000000;
  String _selectedSort = 'Tên (A-Z)';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm & Lọc'),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
            tooltip: 'Bộ lọc nâng cao',
          ),
        ],
      ),
      body: Column(
        children: [
          // Thanh tìm kiếm
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Consumer<SearchProvider>(
              builder: (context, searchProvider, child) {
                return TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: 'Tìm theo tên, mô tả, ưu điểm...',
                    prefixIcon: const Icon(Icons.search, color: Colors.pinkAccent),
                    suffixIcon: searchProvider.hasSearch
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              searchProvider.clearSearch();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.pink[50],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  onChanged: (value) => searchProvider.updateSearchQuery(value),
                );
              },
            ),
          ),

          // Hiển thị kết quả
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, searchProvider, child) {
                List<Flower> filteredList = _applyAdditionalFilters(searchProvider.filteredFlowers);

                if (searchProvider.searchQuery.isEmpty && filteredList.length == searchProvider.allFlowers.length) {
                  return _buildEmptyState('Bắt đầu tìm kiếm hoa yêu thích', Icons.search);
                }

                if (filteredList.isEmpty) {
                  return _buildEmptyState('Không tìm thấy kết quả phù hợp', Icons.search_off);
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Text(
                            'Tìm thấy ${filteredList.length} sản phẩm',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.58,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: filteredList.length,
                        itemBuilder: (context, index) {
                          return FlowerCard(flower: filteredList[index]);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Áp dụng lọc giá và sắp xếp
  List<Flower> _applyAdditionalFilters(List<Flower> inputList) {
    List<Flower> list = inputList.where((f) => f.price <= _maxPrice).toList();
    
    if (_selectedSort == 'Giá thấp đến cao') {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_selectedSort == 'Giá cao đến thấp') {
      list.sort((a, b) => b.price.compareTo(a.price));
    } else if (_selectedSort == 'Tên (A-Z)') {
      list.sort((a, b) => a.name.compareTo(b.name));
    }
    
    return list;
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lọc theo giá tiền', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Slider(
                    value: _maxPrice,
                    min: 0,
                    max: 2000000,
                    divisions: 20,
                    activeColor: Colors.pinkAccent,
                    label: 'Dưới ₫${_maxPrice.toStringAsFixed(0)}',
                    onChanged: (val) {
                      setModalState(() => _maxPrice = val);
                      setState(() {});
                    },
                  ),
                  Text('Dưới ₫${_maxPrice.toStringAsFixed(0)}', style: const TextStyle(color: Colors.pinkAccent)),
                  const SizedBox(height: 20),
                  const Text('Sắp xếp theo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 8,
                    children: ['Tên (A-Z)', 'Giá thấp đến cao', 'Giá cao đến thấp'].map((sort) {
                      final isSelected = _selectedSort == sort;
                      return ChoiceChip(
                        label: Text(sort),
                        selected: isSelected,
                        selectedColor: Colors.pinkAccent,
                        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                        onSelected: (val) {
                          setModalState(() => _selectedSort = sort);
                          setState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent, foregroundColor: Colors.white),
                      child: const Text('ÁP DỤNG'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.pink[100]),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}
