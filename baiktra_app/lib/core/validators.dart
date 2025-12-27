String? requiredField(String? v, {String message = 'Bắt buộc'}) {
  if (v == null || v.trim().isEmpty) return message;
  return null;
}

String? emailField(String? v) {
  final err = requiredField(v);
  if (err != null) return err;
  final value = v!.trim();
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  return ok ? null : 'Email không hợp lệ';
}

String? intField(String? v, {int min = 0, String message = 'Không hợp lệ'}) {
  if (v == null || v.trim().isEmpty) return null;
  final parsed = int.tryParse(v.trim());
  if (parsed == null || parsed < min) return message;
  return null;
}

String? doubleField(String? v, {double min = 0, String message = 'Không hợp lệ'}) {
  if (v == null || v.trim().isEmpty) return null;
  final parsed = double.tryParse(v.trim());
  if (parsed == null || parsed < min) return message;
  return null;
}
