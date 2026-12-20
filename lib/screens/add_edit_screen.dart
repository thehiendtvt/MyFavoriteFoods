import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/vn_locations.dart';
import '../models/category.dart';
import '../models/food_item.dart';
import '../providers/category_provider.dart';
import '../providers/food_provider.dart';
import '../services/storage_service.dart';
import '../widgets/category_dialog.dart';
import '../widgets/food_image.dart';
import '../widgets/picker_field.dart';
import '../widgets/search_picker.dart';

/// Màn hình thêm mới (item == null) hoặc sửa món (item != null).
class AddEditScreen extends StatefulWidget {
  final FoodItem? item;
  const AddEditScreen({super.key, this.item});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dish;
  late final TextEditingController _shop;
  late final TextEditingController _street; // Số nhà + tên đường
  late final TextEditingController _wardText; // Phường/xã nhập tay (khi không phải Đà Nẵng)
  late final TextEditingController _note;
  late final TextEditingController _link;

  late String _province; // Tỉnh/thành, mặc định Đà Nẵng
  String? _ward; // Phường/xã chọn từ danh sách (khi là Đà Nẵng)
  late String _categoryId;
  bool _legacy = false; // Món cũ chỉ có 1 ô địa chỉ

  final _picker = ImagePicker();
  String? _newImagePath; // Ảnh vừa chọn (chưa lưu vào app)
  bool _removeImage = false;
  bool _saving = false;

  bool get _isEdit => widget.item != null;
  bool get _isDefaultProvince => _province == kDefaultProvince;

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    _dish = TextEditingController(text: i?.dishName ?? '');
    _shop = TextEditingController(text: i?.shopName ?? '');
    _note = TextEditingController(text: i?.note ?? '');
    _link = TextEditingController(text: i?.sourceLink ?? '');

    if (i == null) {
      _street = TextEditingController();
      _wardText = TextEditingController();
      _province = kDefaultProvince;
      // Đang lọc nhóm nào thì mặc định thêm vào nhóm đó
      _categoryId = context.read<FoodProvider>().categoryId ?? kOtherCategoryId;
    } else if (i.isLegacyAddress) {
      // Món lưu từ bản cũ: đưa nguyên địa chỉ cũ vào ô số nhà/đường
      _legacy = true;
      _street = TextEditingController(text: i.address);
      _wardText = TextEditingController();
      _province = kDefaultProvince;
      _categoryId = i.categoryId;
    } else {
      _street = TextEditingController(text: i.street);
      _province = i.province.isEmpty ? kDefaultProvince : i.province;
      if (_province == kDefaultProvince) {
        _ward = i.ward.isEmpty ? null : i.ward;
        _wardText = TextEditingController();
      } else {
        _wardText = TextEditingController(text: i.ward);
      }
      _categoryId = i.categoryId;
    }
  }

  @override
  void dispose() {
    for (final c in [_dish, _shop, _street, _wardText, _note, _link]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---------- Ảnh ----------
  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 85);
      if (file != null) {
        setState(() {
          _newImagePath = file.path;
          _removeImage = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể lấy ảnh, vui lòng thử lại')),
      );
    }
  }

  void _showImageSheet() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Chụp ảnh'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Địa chỉ ----------
  Future<void> _pickProvince() async {
    final v = await showSearchPicker(
      context,
      title: 'Chọn tỉnh / thành phố',
      items: kProvinceItems,
      selected: _province,
      autofocus: false,
    );
    if (v != null && v != _province) {
      setState(() {
        _province = v;
        _ward = null; // Đổi tỉnh thì xóa phường/xã đã chọn
        _wardText.clear();
      });
    }
  }

  Future<void> _pickWard() async {
    final v = await showSearchPicker(
      context,
      title: 'Chọn phường / xã',
      items: kDaNangWardItems,
      selected: _ward,
    );
    if (v != null) setState(() => _ward = v);
  }

  // ---------- Nhóm món ----------
  Future<void> _addCategory() async {
    final cats = context.read<CategoryProvider>();
    final res = await showCategoryDialog(
      context,
      takenNames: cats.items.map((e) => e.name).toList(),
    );
    if (res == null) return;
    final c = await cats.add(res.name, res.emoji);
    if (mounted) setState(() => _categoryId = c.id);
  }

  // ---------- Lưu ----------
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final provider = context.read<FoodProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    String? imagePath = widget.item?.imagePath;
    if (_removeImage) imagePath = null;
    if (_newImagePath != null) {
      imagePath = await StorageService.saveImage(_newImagePath!);
    }

    final ward = _isDefaultProvince ? (_ward ?? '') : _wardText.text.trim();
    final street = _street.text.trim();
    final item = FoodItem(
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      dishName: _dish.text.trim(),
      shopName: _shop.text.trim(),
      street: street,
      ward: ward,
      province: _province,
      // Địa chỉ đầy đủ được ghép tự động để hiển thị, sao chép và chỉ đường
      address: FoodItem.composeAddress(
        street: street,
        ward: ward,
        province: _province,
        skipIfContained: _legacy,
      ),
      categoryId: _categoryId,
      note: _note.text.trim(),
      sourceLink: _link.text.trim(),
      imagePath: imagePath,
      createdAt: widget.item?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      await provider.update(item);
    } else {
      await provider.add(item);
    }
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_isEdit ? 'Đã cập nhật món ăn' : 'Đã lưu món ngon mới 😋')),
    );
  }

  String? _required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? 'Vui lòng nhập $label' : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cats = context.watch<CategoryProvider>().items;
    final existing = _removeImage ? null : widget.item?.imagePath;
    final hasPreview = _newImagePath != null || FoodImage.hasImage(existing);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Sửa món ăn' : 'Thêm món mới'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // ----- Ảnh -----
            GestureDetector(
              onTap: _showImageSheet,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: _newImagePath != null
                      ? Image.file(File(_newImagePath!), fit: BoxFit.cover)
                      : hasPreview
                          ? FoodImage(path: existing)
                          : Container(
                              color: cs.primaryContainer,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo_rounded, size: 40, color: cs.primary),
                                  const SizedBox(height: 8),
                                  const Text('Thêm hình ảnh (tùy chọn)'),
                                ],
                              ),
                            ),
                ),
              ),
            ),
            if (hasPreview)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => setState(() {
                    _newImagePath = null;
                    _removeImage = true;
                  }),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Xóa ảnh'),
                ),
              ),
            const SizedBox(height: 16),

            // ----- Tên món, tên quán -----
            TextFormField(
              controller: _dish,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Tên món ăn *',
                prefixIcon: Icon(Icons.ramen_dining_rounded),
              ),
              validator: (v) => _required(v, 'tên món ăn'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _shop,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Tên quán *',
                prefixIcon: Icon(Icons.storefront_rounded),
              ),
              validator: (v) => _required(v, 'tên quán'),
            ),

            // ----- Nhóm món -----
            const SizedBox(height: 18),
            Text('Nhóm món', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in cats)
                  ChoiceChip(
                    label: Text('${c.emoji} ${c.name}'),
                    selected: _categoryId == c.id,
                    showCheckmark: false,
                    selectedColor: cs.primaryContainer,
                    onSelected: (_) => setState(() => _categoryId = c.id),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Thêm nhóm'),
                  onPressed: _addCategory,
                ),
              ],
            ),

            // ----- Địa chỉ -----
            const SizedBox(height: 20),
            Text('Địa chỉ', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _street,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Số nhà, tên đường *',
                hintText: 'VD: 123 Nguyễn Văn Linh, kiệt 25',
                prefixIcon: Icon(Icons.signpost_rounded),
              ),
              validator: (v) => _required(v, 'số nhà / tên đường'),
            ),
            const SizedBox(height: 14),
            if (_isDefaultProvince)
              PickerField(
                label: 'Phường / xã',
                value: _ward,
                icon: Icons.holiday_village_rounded,
                onTap: _pickWard,
                onClear: () => setState(() => _ward = null),
              )
            else
              TextFormField(
                controller: _wardText,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Phường / xã',
                  prefixIcon: Icon(Icons.holiday_village_rounded),
                ),
              ),
            const SizedBox(height: 14),
            PickerField(
              label: 'Tỉnh / thành phố',
              value: _province,
              icon: Icons.location_city_rounded,
              onTap: _pickProvince,
            ),

            // ----- Ghi chú, link -----
            const SizedBox(height: 20),
            TextFormField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                hintText: 'Giờ mở cửa, món nên thử, giá...',
                prefixIcon: Icon(Icons.sticky_note_2_rounded),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _link,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Link nguồn',
                hintText: 'TikTok, Facebook, website...',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isEdit ? 'Lưu thay đổi' : 'Lưu món ngon'),
            ),
          ],
        ),
      ),
    );
  }
}
