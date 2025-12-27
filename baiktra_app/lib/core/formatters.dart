String formatVnd(num value) {
  final v = value.round();
  final digits = v.abs().toString();
  final buf = StringBuffer();
  int count = 0;
  for (int i = digits.length - 1; i >= 0; i--) {
    buf.write(digits[i]);
    count++;
    if (count % 3 == 0 && i != 0) {
      buf.write('.');
    }
  }
  final s = buf.toString().split('').reversed.join();
  final sign = v < 0 ? '-' : '';
  return '$sign$s ₫';
}
