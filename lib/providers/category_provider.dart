import 'package:flutter/foundation.dart';

import '../models/category.dart';
import '../services/storage_service.dart';

/// Quản lý danh sách nhóm món (thêm / sửa / xóa).
class CategoryProvider extends ChangeNotifier {
  List<Category> _items = [];
  List<Category> get items => List.unmodifiable(_items);

  Future<void> load() async {
    var list = StorageService.getCategories();
    // Bảo đảm luôn có nhóm "Khác"
    if (!list.any((c) => c.id == kOtherCategoryId)) {
      final other = kDefaultCategories.last;
      await StorageService.saveCategory(other);
      list = [...list, other];
    }
    _items = _sorted(list);
    notifyListeners();
  }

  List<Category> _sorted(List<Category> list) {
    list.sort((a, b) {
      // "Khác" luôn nằm cuối
      if (a.id == kOtherCategoryId) return 1;
      if (b.id == kOtherCategoryId) return -1;
      return a.order.compareTo(b.order);
    });
    return list;
  }

  Category? byId(String? id) {
    for (final c in _items) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Lấy nhóm theo id; nếu không còn thì trả về nhóm "Khác".
  Category byIdOrOther(String? id) =>
      byId(id) ?? byId(kOtherCategoryId) ?? kDefaultCategories.last;

  Future<Category> add(String name, String emoji) async {
    final maxOrder = _items
        .where((c) => c.id != kOtherCategoryId)
        .fold<int>(0, (m, c) => c.order > m ? c.order : m);
    final c = Category(
      id: 'c${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
      order: maxOrder + 1,
    );
    await StorageService.saveCategory(c);
    _items = _sorted([..._items, c]);
    notifyListeners();
    return c;
  }

  Future<void> update(Category c) async {
    await StorageService.saveCategory(c);
    _items = _sorted([for (final e in _items) e.id == c.id ? c : e]);
    notifyListeners();
  }

  Future<void> delete(String id) async {
    if (id == kOtherCategoryId) return;
    await StorageService.deleteCategory(id);
    _items = _items.where((e) => e.id != id).toList();
    notifyListeners();
  }
}
