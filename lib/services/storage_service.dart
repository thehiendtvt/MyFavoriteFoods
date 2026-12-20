import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/category.dart';
import '../models/food_item.dart';

/// Quản lý toàn bộ dữ liệu local: danh sách món (Hive), cài đặt, file ảnh.
class StorageService {
  static late Box<String> _foods;
  static late Box<String> _settings;
  static late Box<String> _categories;

  /// Gọi 1 lần trong main() trước runApp.
  static Future<void> init() async {
    await Hive.initFlutter();
    _foods = await Hive.openBox<String>('foods');
    _settings = await Hive.openBox<String>('settings');
    _categories = await Hive.openBox<String>('categories');
    // Lần đầu mở app: tạo sẵn bộ nhóm món mặc định
    if (_settings.get('cats_seeded') != '1') {
      for (final c in kDefaultCategories) {
        await _categories.put(c.id, jsonEncode(c.toJson()));
      }
      await _settings.put('cats_seeded', '1');
    }
  }

  // ---------- Nhóm món ----------
  static List<FoodCategory> getCategories() {
    final result = <FoodCategory>[];
    for (final raw in _categories.values) {
      try {
        result.add(FoodCategory.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {}
    }
    return result;
  }

  static Future<void> saveCategory(FoodCategory c) =>
      _categories.put(c.id, jsonEncode(c.toJson()));

  static Future<void> deleteCategory(String id) => _categories.delete(id);

  // ---------- Món ăn ----------
  static List<FoodItem> getAll() {
    final result = <FoodItem>[];
    for (final raw in _foods.values) {
      try {
        result.add(FoodItem.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {
        // Bỏ qua bản ghi lỗi để app không bị crash
      }
    }
    return result;
  }

  static Future<void> save(FoodItem item) =>
      _foods.put(item.id, jsonEncode(item.toJson()));

  static Future<void> delete(String id) => _foods.delete(id);

  // ---------- Ảnh ----------
  /// Copy ảnh vừa chọn/chụp vào thư mục riêng của app để không bị mất.
  static Future<String> saveImage(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final imgDir = Directory('${dir.path}/images');
    if (!imgDir.existsSync()) imgDir.createSync(recursive: true);
    final dot = sourcePath.lastIndexOf('.');
    final ext = dot >= 0 ? sourcePath.substring(dot) : '.jpg';
    final target = '${imgDir.path}/${DateTime.now().microsecondsSinceEpoch}$ext';
    await File(sourcePath).copy(target);
    return target;
  }

  static Future<void> deleteImage(String? path) async {
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  // ---------- Cài đặt giao diện ----------
  static ThemeMode getThemeMode() {
    switch (_settings.get('theme')) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) =>
      _settings.put('theme', mode == ThemeMode.dark ? 'dark' : 'light');
}
