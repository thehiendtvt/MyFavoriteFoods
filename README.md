# 🍜 Món Ngon Của Tôi

Ứng dụng Android (Flutter) giúp bạn **lưu lại món ngon / quán ăn** tình cờ nghe được hoặc thấy trên TikTok, internet, bạn bè kể... Khi cần đi ăn, chỉ cần mở app, gõ tên quán hoặc tên món là ra ngay địa chỉ và ghi chú.

## ✨ Tính năng

- Thêm / sửa / xóa món: tên món, tên quán, nhóm món, địa chỉ, ghi chú, link nguồn, hình ảnh (chụp hoặc chọn từ thư viện), ngày thêm tự động
- **Địa chỉ tách ô**: số nhà + tên đường nhập tay; phường/xã và tỉnh/thành chọn từ danh sách có ô tìm kiếm. Mặc định **Đà Nẵng**, các phường/xã thuộc Đà Nẵng cũ được xếp lên đầu (danh sách 94 phường/xã theo Nghị quyết 1659/NQ-UBTVQH15). Chọn tỉnh khác thì phường/xã nhập tay
- **Nhóm món kiểu Grab**: Trà sữa - Cafe, Bún - Phở - Miến, Cơm... lọc nhanh bằng chip ở trang chủ; tự thêm / sửa / xóa nhóm (món của nhóm bị xóa chuyển về "Khác")
- Tìm kiếm real-time theo tên món hoặc tên quán (gõ `pho` vẫn ra "Phở")
- Xem chi tiết, **sao chép địa chỉ** 1 chạm, nút **Chỉ đường** mở Google Maps
- Mở link nguồn (TikTok, Facebook...) ngay từ màn hình chi tiết
- Lưu dữ liệu hoàn toàn trên máy (Hive), không cần internet hay backend
- Material 3, tông xanh mint nhạt kèm điểm nhấn san hô, hỗ trợ dark mode (nút ở góc phải trang chủ)

## 📁 Cấu trúc thư mục

```
lib/
├── main.dart                  # Điểm vào, cấu hình Provider + theme + tiếng Việt
├── data/vn_locations.dart     # Danh sách tỉnh/thành, phường/xã Đà Nẵng
├── models/                    # FoodItem, Category
├── providers/                 # FoodProvider, CategoryProvider, ThemeProvider
├── services/                  # StorageService (Hive, ảnh), LauncherService (Maps, copy, link)
├── screens/                   # home / detail / add_edit / manage_categories
├── widgets/                   # FoodCard, FoodImage, EmptyState, hộp chọn có tìm kiếm, dialog nhóm
├── theme/app_theme.dart       # Màu sắc + Material 3
└── utils/text_utils.dart      # Bỏ dấu tiếng Việt để tìm kiếm
tools/                         # Script tạo/vá thư mục android
assets/icon/                   # Icon ứng dụng
.github/workflows/build_apk.yml
```

## 🚀 Cài đặt & chạy

Yêu cầu: [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable), Android Studio hoặc Android SDK, Python 3.

```bash
# 1. Tạo thư mục android/ (không ghi đè code) và vá cấu hình
bash tools/setup_android.sh

# 2. Cài thư viện
flutter pub get

# 3. Tạo icon (xem mục Thay icon)
dart run flutter_launcher_icons

# 4. Chạy trên máy thật / giả lập
flutter run
```

> Trên Windows nếu không có `bash`, dùng Git Bash hoặc chạy thủ công:
> `flutter create --platforms=android --org com.monngon --project-name mon_ngon_cua_toi .`
> (sau đó kiểm tra `lib/` và `pubspec.yaml` còn nguyên) rồi `python tools/patch_android.py`.

Script `patch_android.py` làm 3 việc: đặt tên app "Món Ngon Của Tôi", thêm khai báo `queries` để mở được Google Maps/link, và đặt `minSdk = 21`. Nếu lúc build có plugin báo cần minSdk cao hơn, đổi lại `minSdk` trong `android/app/build.gradle(.kts)` (ví dụ 23).

## 📦 Build APK

**Cách 1 – trên máy:**

```bash
flutter build apk --release
```
File nằm ở `build/app/outputs/flutter-apk/app-release.apk`. Có thể cắt nhỏ theo CPU: `flutter build apk --release --split-per-abi`.

**Cách 2 – bằng GitHub Actions (không cần cài gì):**

1. Push toàn bộ project lên GitHub (nhánh `main`)
2. Vào tab **Actions** → workflow **Build APK** (tự chạy khi push, hoặc bấm *Run workflow*)
3. Khi xong, tải file `mon-ngon-cua-toi-apk` ở phần **Artifacts**

APK release mặc định ký bằng debug key, đủ để cài dùng cá nhân. Muốn đăng Google Play thì cần tạo keystore riêng: xem [hướng dẫn ký app](https://docs.flutter.dev/deployment/android#sign-the-app).

## 🎨 Thay icon ứng dụng

1. Chuẩn bị 3 ảnh PNG vuông 1024×1024 trong `assets/icon/`:
   - `icon.png`: icon đầy đủ (dùng cho Android cũ)
   - `icon_fg.png`: phần hình (nền trong suốt, hình nằm gọn ở ~60% giữa ảnh)
   - `icon_bg.png`: ảnh nền (hoặc đổi sang mã màu, ví dụ `adaptive_icon_background: "#FF6A00"`)
2. Cấu hình ở cuối `pubspec.yaml` (mục `flutter_launcher_icons`)
3. Chạy:
   ```bash
   dart run flutter_launcher_icons
   ```
4. Chạy lại app (`flutter run`) hoặc build lại APK. Nếu icon chưa đổi, gỡ app cũ rồi cài lại.

Bộ icon hiện tại đã được tạo sẵn từ hình cloche + dĩa muỗng, nền xanh mint.

## 🛠 Công nghệ

Flutter · Material 3 · Provider · Hive · image_picker · url_launcher · path_provider · intl

## ❓ Gặp lỗi thường gặp

- **Nút "Chỉ đường" không mở được**: kiểm tra đã chạy `tools/setup_android.sh` (cần khai báo `queries` trong AndroidManifest)
- **Không chụp được ảnh trên giả lập**: bật camera ảo trong cấu hình AVD, hoặc dùng "Chọn từ thư viện"
- **Dữ liệu nằm ở đâu?** Trong bộ nhớ riêng của app; gỡ app là mất dữ liệu

## 🔄 Nâng cấp từ bản cũ

Dữ liệu cũ vẫn dùng được: món lưu bằng ô địa chỉ đơn sẽ hiển thị như cũ, khi bấm sửa thì địa chỉ cũ nằm trong ô "Số nhà, tên đường" để bạn tách lại. Món cũ được xếp vào nhóm "Khác".

## 📍 Cập nhật danh sách phường/xã

Danh sách nằm ở `lib/data/vn_locations.dart` (hai mảng `_oldDaNang` và `_oldQuangNam`). Nếu tên đơn vị hành chính thay đổi, chỉ cần sửa trong file này.
