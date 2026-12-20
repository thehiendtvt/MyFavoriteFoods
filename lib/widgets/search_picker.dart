import 'package:flutter/material.dart';

import '../data/vn_locations.dart';
import '../utils/text_utils.dart';

/// Mở hộp chọn có ô tìm kiếm (gõ không dấu vẫn tìm được). Trả về nhãn đã chọn.
Future<String?> showSearchPicker(
  BuildContext context, {
  required String title,
  required List<PickerItem> items,
  String? selected,
  bool autofocus = true,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _PickerSheet(
      title: title,
      items: items,
      selected: selected,
      autofocus: autofocus,
    ),
  );
}

class _PickerSheet extends StatefulWidget {
  final String title;
  final List<PickerItem> items;
  final String? selected;
  final bool autofocus;

  const _PickerSheet({
    required this.title,
    required this.items,
    required this.selected,
    required this.autofocus,
  });

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final q = normalizeText(_query);

    // Dựng danh sách: tiêu đề nhóm + các mục khớp từ khóa
    final rows = <Widget>[];
    String? lastGroup;
    for (final item in widget.items) {
      if (q.isNotEmpty && !normalizeText(item.label).contains(q)) continue;
      if (item.group != null && item.group != lastGroup) {
        lastGroup = item.group;
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text(
            item.group!,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ));
      }
      final isSel = item.label == widget.selected;
      rows.add(ListTile(
        title: Text(item.label),
        trailing: isSel ? Icon(Icons.check_rounded, color: theme.colorScheme.primary) : null,
        selected: isSel,
        onTap: () => Navigator.pop(context, item.label),
      ));
    }

    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: size.height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(widget.title,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: widget.autofocus,
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Gõ để tìm...',
                  prefixIcon: Icon(Icons.search_rounded),
                  isDense: true,
                ),
              ),
            ),
            Flexible(
              child: rows.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('Không có kết quả phù hợp'),
                    )
                  : ListView(shrinkWrap: true, children: rows),
            ),
          ],
        ),
      ),
    );
  }
}
