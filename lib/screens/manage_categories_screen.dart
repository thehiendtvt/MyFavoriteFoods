import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/category_provider.dart';
import '../providers/food_provider.dart';
import '../widgets/category_dialog.dart';

/// Thêm / sửa / xóa nhóm món.
class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CategoryProvider>();
    final foods = context.watch<FoodProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý nhóm món'), centerTitle: true),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: cats.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final c = cats.items[i];
          final isOther = c.id == kOtherCategoryId;
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(c.emoji, style: const TextStyle(fontSize: 20)),
              ),
              title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${foods.countIn(c.id)} món'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Sửa',
                    icon: const Icon(Icons.edit_rounded),
                    onPressed: () => _edit(context, c),
                  ),
                  if (!isOther)
                    IconButton(
                      tooltip: 'Xóa',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () => _delete(context, c),
                    ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm nhóm'),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final cats = context.read<CategoryProvider>();
    final res = await showCategoryDialog(
      context,
      takenNames: cats.items.map((e) => e.name).toList(),
    );
    if (res != null) await cats.add(res.name, res.emoji);
  }

  Future<void> _edit(BuildContext context, FoodCategory c) async {
    final cats = context.read<CategoryProvider>();
    final res = await showCategoryDialog(
      context,
      existing: c,
      takenNames: cats.items.where((e) => e.id != c.id).map((e) => e.name).toList(),
    );
    if (res != null) await cats.update(c.copyWith(name: res.name, emoji: res.emoji));
  }

  Future<void> _delete(BuildContext context, FoodCategory c) async {
    final cats = context.read<CategoryProvider>();
    final foods = context.read<FoodProvider>();
    final count = foods.countIn(c.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xóa nhóm "${c.name}"?'),
        content: Text(count == 0
            ? 'Nhóm này chưa có món nào.'
            : '$count món thuộc nhóm này sẽ được chuyển sang nhóm "Khác".'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(90, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await foods.moveCategory(c.id, kOtherCategoryId);
    if (foods.categoryId == c.id) foods.setCategory(null); // Bỏ lọc nếu đang lọc nhóm này
    await cats.delete(c.id);
  }
}
