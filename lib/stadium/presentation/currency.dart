String formatPrice(int amount) {
  final digits = amount.toString();
  final groups = <String>[];
  for (var end = digits.length; end > 0; end -= 3) {
    groups.add(digits.substring((end - 3).clamp(0, end), end));
  }
  return '${groups.reversed.join('.')} đ';
}
