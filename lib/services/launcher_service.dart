import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Các tiện ích: sao chép, mở Google Maps, mở link nguồn.
class LauncherService {
  /// Sao chép văn bản và hiện thông báo.
  static Future<void> copy(BuildContext context, String text,
      {String message = 'Đã sao chép địa chỉ'}) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Mở Google Maps (app hoặc trình duyệt) tìm theo địa chỉ đã lưu.
  static Future<void> openMaps(BuildContext context, String address) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address,
    });
    await _open(context, uri);
  }

  /// Mở link nguồn (TikTok, Facebook, website...).
  static Future<void> openLink(BuildContext context, String link) async {
    var l = link.trim();
    if (!RegExp(r'^https?://', caseSensitive: false).hasMatch(l)) {
      l = 'https://$l';
    }
    final uri = Uri.tryParse(l);
    if (uri == null) {
      _error(context);
      return;
    }
    await _open(context, uri);
  }

  static Future<void> _open(BuildContext context, Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) _error(context);
    } catch (_) {
      if (context.mounted) _error(context);
    }
  }

  static void _error(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Không thể mở liên kết này')),
    );
  }
}
