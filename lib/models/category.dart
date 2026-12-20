/// Nhóm món (Trà sữa - Cafe, Bún phở miến, Cơm...). Người dùng tự thêm / sửa / xóa được.
const String kOtherCategoryId = 'other'; // Nhóm "Khác": không xóa được, nhận món của nhóm bị xóa

class FoodCategory {
  final String id;
  final String name;
  final String emoji;
  final int order;

  const FoodCategory({
    required this.id,
    required this.name,
    required this.emoji,
    this.order = 0,
  });

  FoodCategory copyWith({String? name, String? emoji, int? order}) => FoodCategory(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        order: order ?? this.order,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'emoji': emoji, 'order': order};

  factory FoodCategory.fromJson(Map<String, dynamic> j) => FoodCategory(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        emoji: j['emoji'] as String? ?? '🍽️',
        order: j['order'] as int? ?? 0,
      );
}

/// Bộ nhóm có sẵn ở lần mở app đầu tiên.
const List<FoodCategory> kDefaultCategories = [
  FoodCategory(id: 'milktea_cafe', name: 'Trà sữa - Cafe', emoji: '🧋', order: 1),
  FoodCategory(id: 'noodle', name: 'Bún - Phở - Miến', emoji: '🍜', order: 2),
  FoodCategory(id: 'mi_chao', name: 'Mì - Cháo', emoji: '🥢', order: 3),
  FoodCategory(id: 'rice', name: 'Cơm', emoji: '🍚', order: 4),
  FoodCategory(id: 'banhmi_xoi', name: 'Bánh mì - Xôi', emoji: '🥖', order: 5),
  FoodCategory(id: 'snack', name: 'Ăn vặt', emoji: '🍢', order: 6),
  FoodCategory(id: 'hotpot_grill', name: 'Lẩu - Nướng', emoji: '🍲', order: 7),
  FoodCategory(id: 'seafood', name: 'Hải sản', emoji: '🦐', order: 8),
  FoodCategory(id: 'vegan', name: 'Món chay', emoji: '🥗', order: 9),
  FoodCategory(id: kOtherCategoryId, name: 'Khác', emoji: '🍽️', order: 999),
];
