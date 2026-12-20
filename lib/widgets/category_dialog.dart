import 'package:flutter/material.dart';

import '../models/category.dart';
import '../utils/text_utils.dart';

const _emojiChoices = [
  '🧋', '☕', '🍜', '🍝', '🥢', '🍚', '🥖', '🍢', '🍲', '🍖', '🦐', '🥗',
  '🍰', '🍨', '🍕', '🍔', '🍣', '🥟', '🍗', '🥩', '🍳', '🌮', '🥘', '🍹',
];

/// Hộp thoại thêm / sửa nhóm món. Trả về (tên, emoji) hoặc null nếu hủy.
Future<({String name, String emoji})?> showCategoryDialog(
  BuildContext context, {
  FoodCategory? existing,
  required List<String> takenNames,
}) {
  return showDialog<({String name, String emoji})>(
    context: context,
    builder: (_) => _CategoryDialog(existing: existing, takenNames: takenNames),
  );
}

class _CategoryDialog extends StatefulWidget {
  final FoodCategory? existing;
  final List<String> takenNames;
  const _CategoryDialog({this.existing, required this.takenNames});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final TextEditingController _name;
  late String _emoji;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _emoji = widget.existing?.emoji ?? _emojiChoices.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isOther = widget.existing?.id == kOtherCategoryId;
    return AlertDialog(
      title: Text(widget.existing == null ? 'Thêm nhóm món' : 'Sửa nhóm món'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _name,
                enabled: !isOther, // Nhóm "Khác" giữ nguyên tên
                autofocus: !isOther,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Tên nhóm', hintText: 'VD: Bánh ngọt'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return 'Vui lòng nhập tên nhóm';
                  final n = normalizeText(t);
                  if (widget.takenNames.any((e) => normalizeText(e) == n)) {
                    return 'Nhóm này đã có rồi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text('Chọn biểu tượng'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final e in _emojiChoices)
                    GestureDetector(
                      onTap: () => setState(() => _emoji = e),
                      child: Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: e == _emoji ? cs.primaryContainer : null,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: e == _emoji ? cs.primary : cs.outlineVariant,
                            width: e == _emoji ? 2 : 1,
                          ),
                        ),
                        child: Text(e, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(90, 44)),
          onPressed: () {
            if (isOther || _formKey.currentState!.validate()) {
              Navigator.pop(context, (name: _name.text.trim(), emoji: _emoji));
            }
          },
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}
