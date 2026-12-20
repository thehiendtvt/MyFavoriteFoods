import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Hiển thị ảnh món ăn; nếu chưa có ảnh thì hiện hình minh họa dễ thương.
class FoodImage extends StatelessWidget {
  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const FoodImage({
    super.key,
    this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  static bool hasImage(String? path) => path != null && File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    if (hasImage(path)) {
      return Image.file(File(path!), width: width, height: height, fit: fit);
    }
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFE0F5F0), Color(0xFFBDEBE2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.ramen_dining_rounded, size: 40, color: AppColors.primary),
      ),
    );
  }
}
