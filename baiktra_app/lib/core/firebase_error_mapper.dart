import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';


Object _unwrapConvertedFutureError(Object error) {
  // Unwrap AsyncError first (common when errors cross zones/futures).
  if (error is AsyncError) {
    final inner = error.error;
    return _unwrapConvertedFutureError(inner);
  }

  // On Flutter Web, JS promise rejections can surface as a boxed error with
  // `.error` and `.stack` properties (the message mentions "converted Future").
  // We intentionally use dynamic access so this stays platform-agnostic.
  try {
    final dynamic dyn = error;
    final Object? inner = dyn.error as Object?;
    if (inner != null && !identical(inner, error)) return _unwrapConvertedFutureError(inner);
  } catch (_) {
    // Ignore and fall back to original error.
  }

  // Some JS-interop objects expose properties via index operator.
  try {
    final dynamic dyn = error;
    final Object? inner = dyn['error'] as Object?;
    if (inner != null && !identical(inner, error)) return _unwrapConvertedFutureError(inner);
  } catch (_) {
    // Ignore.
  }

  // Some wrappers use `.exception`.
  try {
    final dynamic dyn = error;
    final Object? inner = dyn.exception as Object?;
    if (inner != null && !identical(inner, error)) return _unwrapConvertedFutureError(inner);
  } catch (_) {
    // Ignore.
  }

  try {
    final dynamic dyn = error;
    final Object? inner = dyn['exception'] as Object?;
    if (inner != null && !identical(inner, error)) return _unwrapConvertedFutureError(inner);
  } catch (_) {
    // Ignore.
  }

  return error;
}

String? _tryExtractBoxedWebErrorDetails(Object error) {
  // Best-effort extraction for Flutter web boxed errors.
  // Returns a string that often contains the real Firebase/Firestore code/message.
  try {
    final dynamic dyn = error;

    dynamic v;
    try {
      v = dyn.error;
      if (v != null) return v.toString();
    } catch (_) {}
    try {
      v = dyn['error'];
      if (v != null) return v.toString();
    } catch (_) {}

    try {
      v = dyn.message;
      if (v != null) return v.toString();
    } catch (_) {}
    try {
      v = dyn['message'];
      if (v != null) return v.toString();
    } catch (_) {}

    // Include code if present.
    String? code;
    try {
      final c = dyn.code;
      if (c != null) code = c.toString();
    } catch (_) {}
    try {
      final c = dyn['code'];
      if (c != null) code = c.toString();
    } catch (_) {}

    String? stack;
    try {
      final s = dyn.stack;
      if (s != null) stack = s.toString();
    } catch (_) {}
    try {
      final s = dyn['stack'];
      if (s != null) stack = s.toString();
    } catch (_) {}

    if (code != null || stack != null) {
      return [
        if (code != null) 'code=$code',
        if (stack != null && stack.isNotEmpty) stack,
      ].join('\n');
    }
  } catch (_) {
    // Ignore.
  }
  return null;
}

String friendlyFirebaseError(Object error) {
  final unwrapped = _unwrapConvertedFutureError(error);
  final raw = unwrapped.toString();
  if (raw.contains('firestore.googleapis.com') &&
      (raw.contains('API has not been used') || raw.contains('is disabled'))) {
    return 'Cloud Firestore API đang tắt/chưa được bật cho project Firebase. Vào Firebase Console → Build → Firestore Database → Create database (hoặc bật API trong Google Cloud Console), đợi vài phút rồi thử lại.';
  }

  // Heuristics for web/interop errors where we may not get a FirebaseException.
  final lower = raw.toLowerCase();
  if (lower.contains('missing or insufficient permissions') || lower.contains('permission-denied')) {
    return 'Firestore bị chặn bởi Rules (permission-denied). Vì app không dùng FirebaseAuth nên hãy mở Firebase Console → Firestore → Rules và cho phép đọc/ghi để test (ví dụ test mode).';
  }
  if (lower.contains('requires an index') || lower.contains('failed-precondition') && lower.contains('index')) {
    return 'Firestore cần tạo Index cho truy vấn này. Mở link tạo index trong log/Console, tạo index rồi thử lại.';
  }
  if (lower.contains('dart exception thrown from converted future')) {
    // Try to extract boxed details from the original error.
    final details = _tryExtractBoxedWebErrorDetails(error);
    if (details != null && details.trim().isNotEmpty) {
      // Re-run mapping on extracted string.
      final dLower = details.toLowerCase();
      if (dLower.contains('missing or insufficient permissions') || dLower.contains('permission-denied')) {
        return 'Firestore bị chặn bởi Rules (permission-denied). Vì app không dùng FirebaseAuth nên hãy mở Firebase Console → Firestore → Rules và cho phép đọc/ghi để test (ví dụ test mode).';
      }
      if (dLower.contains('requires an index') || (dLower.contains('failed-precondition') && dLower.contains('index'))) {
        return 'Firestore cần tạo Index cho truy vấn này. Mở link tạo index trong log/Console, tạo index rồi thử lại.';
      }
      return details;
    }

    // If we still see this after extraction attempts, give a helpful hint.
    return 'Lỗi Firebase/Firestore trên Web (Promise → Future). Thường do Firestore Rules chặn ghi/đọc hoặc lỗi Index. Hãy mở DevTools Console để xem chi tiết lỗi gốc.';
  }

  if (unwrapped is FirebaseException) {
    final code = unwrapped.code;
    switch (code) {
      case 'permission-denied':
        return 'Firestore bị chặn bởi Rules (permission-denied). Hãy mở Firebase Console → Firestore → Rules và cho phép đọc/ghi để test.';
      case 'unavailable':
        return 'Không kết nối được Firestore (unavailable). Kiểm tra mạng và thử lại.';
      case 'failed-precondition':
        return 'Firestore chưa sẵn sàng/thiếu index (failed-precondition). Kiểm tra Firebase Console.';
      default:
        return 'Firebase error ($code): ${unwrapped.message ?? raw}';
    }
  }
  return raw;
}
