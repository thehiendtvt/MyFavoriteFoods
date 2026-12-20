/// Dữ liệu địa giới để chọn trong form địa chỉ.
/// Nguồn phường/xã Đà Nẵng: Nghị quyết 1659/NQ-UBTVQH15 (16/06/2025) - 94 đơn vị cấp xã,
/// có hiệu lực từ 01/07/2025 (Đà Nẵng sáp nhập Quảng Nam, không còn quận/huyện).
library;

const String kDefaultProvince = 'Đà Nẵng';
const String kGroupOldDaNang = 'Khu vực Đà Nẵng (cũ)';
const String kGroupOldQuangNam = 'Khu vực Quảng Nam (cũ)';

/// Một lựa chọn trong hộp chọn có tìm kiếm.
class PickerItem {
  final String label;
  final String? group; // Tiêu đề nhóm hiển thị phía trên
  const PickerItem(this.label, [this.group]);
}

// ---------- 34 tỉnh / thành phố (từ 01/07/2025) ----------
const _cities = ['Hà Nội', 'TP. Hồ Chí Minh', 'Hải Phòng', 'Huế', 'Cần Thơ'];
const _provinces = [
  'An Giang', 'Bắc Ninh', 'Cà Mau', 'Cao Bằng', 'Đắk Lắk', 'Điện Biên',
  'Đồng Nai', 'Đồng Tháp', 'Gia Lai', 'Hà Tĩnh', 'Hưng Yên', 'Khánh Hòa',
  'Lai Châu', 'Lâm Đồng', 'Lạng Sơn', 'Lào Cai', 'Nghệ An', 'Ninh Bình',
  'Phú Thọ', 'Quảng Ngãi', 'Quảng Ninh', 'Quảng Trị', 'Sơn La', 'Tây Ninh',
  'Thái Nguyên', 'Thanh Hóa', 'Tuyên Quang', 'Vĩnh Long',
];

final List<PickerItem> kProvinceItems = [
  const PickerItem(kDefaultProvince, 'Mặc định'),
  for (final c in _cities) PickerItem(c, 'Thành phố trực thuộc Trung ương'),
  for (final p in _provinces) PickerItem(p, 'Tỉnh'),
];

// ---------- Phường / xã của thành phố Đà Nẵng (mới) ----------
// Nhóm 1: thuộc Đà Nẵng (cũ) - xếp lên đầu, các phường trung tâm trước.
const _oldDaNang = [
  'Phường Hải Châu', 'Phường Thanh Khê', 'Phường Sơn Trà', 'Phường Ngũ Hành Sơn',
  'Phường Cẩm Lệ', 'Phường Liên Chiểu', 'Phường Hòa Cường', 'Phường An Khê',
  'Phường An Hải', 'Phường Hòa Khánh', 'Phường Hải Vân', 'Phường Hòa Xuân',
  'Xã Hòa Vang', 'Xã Hòa Tiến', 'Xã Bà Nà', 'Đặc khu Hoàng Sa',
];

// Nhóm 2: thuộc Quảng Nam (cũ) - phường trước, xã sau.
const _oldQuangNam = [
  'Phường Hội An', 'Phường Hội An Đông', 'Phường Hội An Tây', 'Phường Tam Kỳ',
  'Phường Quảng Phú', 'Phường Hương Trà', 'Phường Bàn Thạch', 'Phường Điện Bàn',
  'Phường Điện Bàn Đông', 'Phường Điện Bàn Bắc', 'Phường An Thắng',
  'Xã Núi Thành', 'Xã Tam Mỹ', 'Xã Tam Anh', 'Xã Đức Phú', 'Xã Tam Xuân',
  'Xã Tây Hồ', 'Xã Chiên Đàn', 'Xã Phú Ninh', 'Xã Lãnh Ngọc', 'Xã Tiên Phước',
  'Xã Thạnh Bình', 'Xã Sơn Cẩm Hà', 'Xã Trà Liên', 'Xã Trà Giáp', 'Xã Trà Tân',
  'Xã Trà Đốc', 'Xã Trà My', 'Xã Nam Trà My', 'Xã Trà Tập', 'Xã Trà Vân',
  'Xã Trà Linh', 'Xã Trà Leng', 'Xã Thăng Bình', 'Xã Thăng An', 'Xã Thăng Trường',
  'Xã Thăng Điền', 'Xã Thăng Phú', 'Xã Đồng Dương', 'Xã Quế Sơn Trung',
  'Xã Quế Sơn', 'Xã Xuân Phú', 'Xã Nông Sơn', 'Xã Quế Phước', 'Xã Duy Nghĩa',
  'Xã Nam Phước', 'Xã Duy Xuyên', 'Xã Thu Bồn', 'Xã Điện Bàn Tây', 'Xã Gò Nổi',
  'Xã Đại Lộc', 'Xã Hà Nha', 'Xã Thượng Đức', 'Xã Vu Gia', 'Xã Phú Thuận',
  'Xã Thạnh Mỹ', 'Xã Bến Giằng', 'Xã Nam Giang', 'Xã Đắc Pring', 'Xã La Dêê',
  'Xã La Êê', 'Xã Sông Vàng', 'Xã Sông Kôn', 'Xã Đông Giang', 'Xã Bến Hiên',
  'Xã Avương', 'Xã Tây Giang', 'Xã Hùng Sơn', 'Xã Hiệp Đức', 'Xã Việt An',
  'Xã Phước Trà', 'Xã Khâm Đức', 'Xã Phước Năng', 'Xã Phước Chánh',
  'Xã Phước Thành', 'Xã Phước Hiệp', 'Xã Tam Hải', 'Xã Tân Hiệp',
];

final List<PickerItem> kDaNangWardItems = [
  for (final w in _oldDaNang) PickerItem(w, kGroupOldDaNang),
  for (final w in _oldQuangNam) PickerItem(w, kGroupOldQuangNam),
];
