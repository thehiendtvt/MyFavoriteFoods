/// Nhóm món (Trà sữa - Cafe, Bún phở miến, Cơm...). Người dùng tự thêm / sửa / xóa được.
const String kOtherCategoryId = 'other'; // Nhóm "Khác": không xóa được, nhận món của nhóm bị xóa

class Category {
  final String id;
  final String name;
  final String emoji;
  final int order;

  const Category({
    required this.id,
    required this.name,
    required this.emoji,
    this.order = 0,
  });

  Category copyWith({String? name, String? emoji, int? order}) => Category(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        order: order ?? this.order,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'emoji': emoji, 'order': order};

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        emoji: j['emoji'] as String? ?? '🍽️',
        order: j['order'] as int? ?? 0,
      );
}

/// Bộ nhóm có sẵn ở lần mở app đầu tiên.
const List<Category> kDefaultCategories = [
  Category(id: 'milktea_cafe', name: 'Trà sữa - Cafe', emoji: '🧋', order: 1),
  Category(id: 'noodle', name: 'Bún - Phở - Miến', emoji: '🍜', order: 2),
  Category(id: 'mi_chao', name: 'Mì - Cháo', emoji: '🥢', order: 3),
  Category(id: 'rice', name: 'Cơm', emoji: '🍚', order: 4),
  Category(id: 'banhmi_xoi', name: 'Bánh mì - Xôi', emoji: '🥖', order: 5),
  Category(id: 'snack', name: 'Ăn vặt', emoji: '🍢', order: 6),
  Category(id: 'hotpot_grill', name: 'Lẩu - Nướng', emoji: '🍲', order: 7),
  Category(id: 'seafood', name: 'Hải sản', emoji: '🦐', order: 8),
  Category(id: 'vegan', name: 'Món chay', emoji: '🥗', order: 9),
  Category(id: kOtherCategoryId, name: 'Khác', emoji: '🍽️', order: 999),
];
