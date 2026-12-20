import '../utils/text_utils.dart';

/// Model một món ngon / quán ăn đã lưu.
class FoodItem {
  final String id;
  final String dishName; // Tên món (bắt buộc)
  final String shopName; // Tên quán (bắt buộc)
  final String address; // Địa chỉ đầy đủ đã ghép (dùng để hiển thị, sao chép, chỉ đường)
  final String street; // Số nhà + tên đường (nhập tay)
  final String ward; // Phường / xã
  final String province; // Tỉnh / thành phố
  final String categoryId; // Nhóm món
  final String note; // Ghi chú (có thể trống)
  final String sourceLink; // Link nguồn: TikTok, Facebook... (tùy chọn)
  final String? imagePath; // Đường dẫn ảnh trong bộ nhớ app (tùy chọn)
  final DateTime createdAt; // Ngày thêm (tự động)

  const FoodItem({
    required this.id,
    required this.dishName,
    required this.shopName,
    required this.address,
    this.street = '',
    this.ward = '',
    this.province = '',
    this.categoryId = 'other',
    this.note = '',
    this.sourceLink = '',
    this.imagePath,
    required this.createdAt,
  });

  /// Món cũ (lưu từ bản trước) chỉ có 1 ô địa chỉ, chưa tách thành phần.
  bool get isLegacyAddress => street.isEmpty && ward.isEmpty && province.isEmpty;

  /// Ghép số nhà/đường + phường/xã + tỉnh/thành thành 1 địa chỉ đầy đủ.
  /// [skipIfContained]: bỏ thành phần đã có sẵn trong [street] (dùng khi sửa món cũ).
  static String composeAddress({
    required String street,
    String ward = '',
    String province = '',
    bool skipIfContained = false,
  }) {
    final parts = <String>[street.trim()];
    final base = normalizeText(street);
    for (final p in [ward, province]) {
      final t = p.trim();
      if (t.isEmpty) continue;
      if (skipIfContained && base.contains(normalizeText(t))) continue;
      parts.add(t);
    }
    return parts.where((e) => e.isNotEmpty).join(', ');
  }

  /// Chuyển sang Map để lưu vào Hive (dưới dạng JSON string).
  Map<String, dynamic> toJson() => {
        'id': id,
        'dishName': dishName,
        'shopName': shopName,
        'address': address,
        'street': street,
        'ward': ward,
        'province': province,
        'categoryId': categoryId,
        'note': note,
        'sourceLink': sourceLink,
        'imagePath': imagePath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) => FoodItem(
        id: json['id'] as String,
        dishName: json['dishName'] as String? ?? '',
        shopName: json['shopName'] as String? ?? '',
        address: json['address'] as String? ?? '',
        street: json['street'] as String? ?? '',
        ward: json['ward'] as String? ?? '',
        province: json['province'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? 'other',
        note: json['note'] as String? ?? '',
        sourceLink: json['sourceLink'] as String? ?? '',
        imagePath: json['imagePath'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
