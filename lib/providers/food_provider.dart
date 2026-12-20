import 'package:flutter/foundation.dart';

import '../models/food_item.dart';
import '../services/storage_service.dart';
import '../utils/text_utils.dart';

/// Quản lý danh sách món ăn + tìm kiếm real-time.
class FoodProvider extends ChangeNotifier {
  List<FoodItem> _items = [];
  String _query = '';

  int get total => _items.length;
  bool get isEmpty => _items.isEmpty;
  String get query => _query;

  /// Danh sách đã lọc theo từ khóa (tên món hoặc tên quán, không phân biệt dấu).
  List<FoodItem> get items {
    if (_query.trim().isEmpty) return List.unmodifiable(_items);
    final q = normalizeText(_query);
    return _items
        .where((e) =>
            normalizeText(e.dishName).contains(q) ||
            normalizeText(e.shopName).contains(q))
        .toList();
  }

  void load() {
    _items = StorageService.getAll()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // Mới nhất lên đầu
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  FoodItem? byId(String id) {
    for (final e in _items) {
      if (e.id == id) return e;
    }
    return null;
  }

  Future<void> add(FoodItem item) async {
    await StorageService.save(item);
    _items.insert(0, item);
    notifyListeners();
  }

  Future<void> update(FoodItem item) async {
    final i = _items.indexWhere((e) => e.id == item.id);
    if (i < 0) return;
    final old = _items[i];
    // Ảnh cũ không còn dùng -> xóa file để đỡ tốn bộ nhớ
    if (old.imagePath != null && old.imagePath != item.imagePath) {
      await StorageService.deleteImage(old.imagePath);
    }
    await StorageService.save(item);
    _items[i] = item;
    notifyListeners();
  }

  Future<void> delete(String id) async {
    final item = byId(id);
    if (item == null) return;
    await StorageService.deleteImage(item.imagePath);
    await StorageService.delete(id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
