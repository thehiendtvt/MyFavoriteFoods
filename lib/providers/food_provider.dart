import 'package:flutter/foundation.dart';

import '../models/food_item.dart';
import '../services/storage_service.dart';
import '../utils/text_utils.dart';

/// Quản lý danh sách món ăn + tìm kiếm real-time.
class FoodProvider extends ChangeNotifier {
  List<FoodItem> _items = [];
  String _query = '';
  String? _categoryId; // null = hiện tất cả nhóm

  int get total => _items.length;
  bool get isEmpty => _items.isEmpty;
  String get query => _query;
  String? get categoryId => _categoryId;

  /// Danh sách đã lọc theo nhóm + từ khóa (tên món hoặc tên quán, không phân biệt dấu).
  List<FoodItem> get items {
    Iterable<FoodItem> list = _items;
    if (_categoryId != null) {
      list = list.where((e) => e.categoryId == _categoryId);
    }
    if (_query.trim().isNotEmpty) {
      final q = normalizeText(_query);
      list = list.where((e) =>
          normalizeText(e.dishName).contains(q) ||
          normalizeText(e.shopName).contains(q));
    }
    return list.toList();
  }

  /// Số món trong một nhóm (không phụ thuộc bộ lọc).
  int countIn(String categoryId) =>
      _items.where((e) => e.categoryId == categoryId).length;

  void setCategory(String? id) {
    _categoryId = id;
    notifyListeners();
  }

  /// Chuyển toàn bộ món từ nhóm [from] sang nhóm [to] (khi xóa nhóm).
  Future<void> moveCategory(String from, String to) async {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].categoryId != from) continue;
      final m = _items[i].toJson()..['categoryId'] = to;
      final moved = FoodItem.fromJson(m);
      await StorageService.save(moved);
      _items[i] = moved;
    }
    notifyListeners();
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
