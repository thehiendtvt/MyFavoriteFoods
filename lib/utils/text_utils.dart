/// Nhóm ký tự có dấu -> ký tự không dấu tương ứng.
const _groups = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final Map<String, String> _map = {
  for (final e in _groups.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// Bỏ dấu tiếng Việt + viết thường, để tìm kiếm "pho" vẫn ra "Phở".
String normalizeText(String input) {
  final lower = input.toLowerCase().trim();
  final sb = StringBuffer();
  for (final ch in lower.split('')) {
    sb.write(_map[ch] ?? ch);
  }
  return sb.toString();
}
