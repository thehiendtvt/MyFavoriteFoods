/// Model một món ngon / quán ăn đã lưu.
class FoodItem {
  final String id;
  final String dishName; // Tên món (bắt buộc)
  final String shopName; // Tên quán (bắt buộc)
  final String address; // Địa chỉ đầy đủ (bắt buộc)
  final String note; // Ghi chú (có thể trống)
  final String sourceLink; // Link nguồn: TikTok, Facebook... (tùy chọn)
  final String? imagePath; // Đường dẫn ảnh trong bộ nhớ app (tùy chọn)
  final DateTime createdAt; // Ngày thêm (tự động)

  const FoodItem({
    required this.id,
    required this.dishName,
    required this.shopName,
    required this.address,
    this.note = '',
    this.sourceLink = '',
    this.imagePath,
    required this.createdAt,
  });

  /// Chuyển sang Map để lưu vào Hive (dưới dạng JSON string).
  Map<String, dynamic> toJson() => {
        'id': id,
        'dishName': dishName,
        'shopName': shopName,
        'address': address,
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
        note: json['note'] as String? ?? '',
        sourceLink: json['sourceLink'] as String? ?? '',
        imagePath: json['imagePath'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
