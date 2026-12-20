import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/category_provider.dart';
import '../providers/food_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/food_card.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';
import 'manage_categories_screen.dart';

/// Màn hình chính: thanh tìm kiếm + danh sách món đã lưu.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final cats = context.watch<CategoryProvider>();
    final items = provider.items;

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context, provider),
          _buildChips(context, provider, cats),
          Expanded(
            child: provider.isEmpty
                ? const EmptyState()
                : items.isEmpty
                    ? const EmptyState(isSearch: true)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => FoodCard(
                          item: items[i],
                          category: cats.byIdOrOther(items[i].categoryId),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailScreen(foodId: items[i].id),
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm món'),
      ),
    );
  }

  /// Hàng chip lọc theo nhóm món (kiểu Grab) + nút quản lý nhóm.
  Widget _buildChips(BuildContext context, FoodProvider provider, CategoryProvider cats) {
    final cs = Theme.of(context).colorScheme;
    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            selectedColor: cs.primaryContainer,
            labelStyle: TextStyle(
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              color: selected ? cs.onPrimaryContainer : null,
            ),
            onSelected: (_) => onTap(),
          ),
        );
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
        children: [
          chip('Tất cả', provider.categoryId == null, () => provider.setCategory(null)),
          for (final c in cats.items)
            chip('${c.emoji} ${c.name}', provider.categoryId == c.id,
                () => provider.setCategory(provider.categoryId == c.id ? null : c.id)),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: const Icon(Icons.tune_rounded, size: 18),
              label: const Text('Quản lý'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageCategoriesScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Phần đầu trang: gradient cam + tiêu đề + ô tìm kiếm.
  Widget _buildHeader(BuildContext context, FoodProvider provider) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 12, 20, 20),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.restaurant_menu_rounded, color: Colors.white, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Món Ngon Của Tôi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      provider.isEmpty
                          ? 'Nơi lưu những quán ngon bạn tìm thấy'
                          : 'Đã lưu ${provider.total} món ngon',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isDark ? 'Chế độ sáng' : 'Chế độ tối',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: Colors.white,
                ),
                onPressed: () =>
                    context.read<ThemeProvider>().toggle(currentlyDark: isDark),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchCtrl,
            onChanged: provider.setQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Tìm tên món hoặc tên quán...',
              prefixIcon: const Icon(Icons.search_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              // Nút xóa nhanh từ khóa
              suffixIcon: ValueListenableBuilder<TextEditingValue>(
                valueListenable: _searchCtrl,
                builder: (_, v, __) => v.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          provider.setQuery('');
                        },
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
