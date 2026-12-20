import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Màn hình trống: chưa có món nào, hoặc tìm không thấy kết quả.
class EmptyState extends StatelessWidget {
  final bool isSearch;
  const EmptyState({super.key, this.isSearch = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.secondaryContainer,
              ),
              child: Icon(
                isSearch ? Icons.search_off_rounded : Icons.restaurant_rounded,
                size: 56,
                color: AppColors.orange,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isSearch ? 'Không tìm thấy món nào' : 'Chưa có món nào...',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              isSearch
                  ? 'Thử tìm bằng tên món hoặc tên quán khác nhé 🍜'
                  : 'Hãy thêm món ngon đầu tiên nhé! 😋\nBấm nút "Thêm món" bên dưới.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
