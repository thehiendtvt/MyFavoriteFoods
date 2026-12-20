import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/food_item.dart';
import '../providers/category_provider.dart';
import '../providers/food_provider.dart';
import '../services/launcher_service.dart';
import '../widgets/food_image.dart';
import 'add_edit_screen.dart';

/// Chi tiết một món / quán.
class DetailScreen extends StatelessWidget {
  final String foodId;
  const DetailScreen({super.key, required this.foodId});

  @override
  Widget build(BuildContext context) {
    // watch để tự cập nhật sau khi sửa
    final item = context.watch<FoodProvider>().byId(foodId);
    if (item == null) return const Scaffold(); // đã bị xóa

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final category = context.watch<CategoryProvider>().byIdOrOther(item.categoryId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filledTonal(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              IconButton.filledTonal(
                tooltip: 'Sửa',
                icon: const Icon(Icons.edit_rounded),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddEditScreen(item: item)),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                tooltip: 'Xóa',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, item),
              ),
              const SizedBox(width: 10),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: FoodImage.hasImage(item.imagePath)
                    ? () => _viewFullImage(context, item)
                    : null,
                child: Hero(
                  tag: 'food_image_${item.id}',
                  child: FoodImage(path: item.imagePath),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.dishName,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(Icons.storefront_rounded, color: cs.secondary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        item.shopName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: cs.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: Text(category.emoji),
                      label: Text(category.name),
                      backgroundColor: cs.primaryContainer,
                      labelStyle: TextStyle(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide.none,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _InfoCard(
                    icon: Icons.place_rounded,
                    label: 'Địa chỉ',
                    value: item.address,
                    trailing: IconButton(
                      tooltip: 'Sao chép địa chỉ',
                      icon: const Icon(Icons.copy_rounded),
                      onPressed: () => LauncherService.copy(context, item.address),
                    ),
                  ),
                  if (item.note.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoCard(
                      icon: Icons.sticky_note_2_rounded,
                      label: 'Ghi chú',
                      value: item.note,
                    ),
                  ],
                  if (item.sourceLink.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoCard(
                      icon: Icons.link_rounded,
                      label: 'Link nguồn',
                      value: item.sourceLink,
                      onTap: () => LauncherService.openLink(context, item.sourceLink),
                      trailing: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Icon(Icons.open_in_new_rounded),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _InfoCard(
                    icon: Icons.event_rounded,
                    label: 'Ngày thêm',
                    value: DateFormat('dd/MM/yyyy HH:mm').format(item.createdAt),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Hai nút hành động chính luôn nằm dưới màn hình
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => LauncherService.copy(context, item.address),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Sao chép'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => LauncherService.openMaps(context, item.address),
                  icon: const Icon(Icons.directions_rounded),
                  label: const Text('Chỉ đường'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, FoodItem item) async {
    final provider = context.read<FoodProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa món này?'),
        content: Text('"${item.dishName}" tại ${item.shopName} sẽ bị xóa vĩnh viễn.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.pop(context); // Thoát màn hình chi tiết trước
    await provider.delete(item.id);
  }

  void _viewFullImage(BuildContext context, FoodItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              child: FoodImage(path: item.imagePath, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

/// Khối thông tin (icon + nhãn + nội dung) dạng card.
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: theme.textTheme.labelMedium
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 2),
                    Text(value, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}
