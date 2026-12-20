import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/food_item.dart';
import '../services/launcher_service.dart';
import 'food_image.dart';

/// Card hiển thị một món ở danh sách chính.
class FoodCard extends StatelessWidget {
  final FoodItem item;
  final FoodCategory? category;
  final VoidCallback onTap;

  const FoodCard({super.key, required this.item, this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Hero(
                tag: 'food_image_${item.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: FoodImage(path: item.imagePath, width: 92, height: 92),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.dishName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      Icon(Icons.storefront_rounded, size: 16, color: cs.secondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.shopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: cs.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.place_rounded, size: 16, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    if (category != null) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: cs.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${category!.emoji} ${category!.name}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: cs.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // Nút sao chép địa chỉ nhanh
              IconButton(
                tooltip: 'Sao chép địa chỉ',
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => LauncherService.copy(context, item.address),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
