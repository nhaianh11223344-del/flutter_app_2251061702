import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';

import 'package:baiktra_app/core/firebase_error_mapper.dart';
import 'package:baiktra_app/firebase/firebase_bootstrap.dart';
import 'package:baiktra_app/data/services/firestore_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var ready = true;
  try {
    await FirebaseBootstrap.ensureInitialized();
  } catch (_) {
    ready = false;
  }

  runApp(_CreateAdminApp(firebaseReady: ready));
}

class _CreateAdminApp extends StatelessWidget {
  final bool firebaseReady;

  const _CreateAdminApp({required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: _CreateAdminHome(firebaseReady: firebaseReady),
    );
  }
}

class _CreateAdminHome extends StatefulWidget {
  final bool firebaseReady;

  const _CreateAdminHome({required this.firebaseReady});

  @override
  State<_CreateAdminHome> createState() => _CreateAdminHomeState();
}

class _CreateAdminHomeState extends State<_CreateAdminHome> {
  bool _busy = false;
  String _log = '';

  void _append(String msg) {
    setState(() => _log = (_log.isEmpty ? msg : '$_log\n$msg'));
  }

  Future<void> _createAdmin() async {
    setState(() => _busy = true);
    try {
      // NOTE: Plaintext password is used for this assignment because FirebaseAuth
      // is not allowed in the constraints.
      const email = 'admin@gmail.com';
      const password = '123';

      final customers = FirestoreService.customers();
      final ref = customers.doc('admin');

      await ref.set({
        'email': email,
        'password': password,
        'role': 'admin',
        'fullName': 'Administrator',
        'phoneNumber': '0000000000',
        'address': 'Admin Address',
        'city': 'Admin City',
        'postalCode': '00000',
        'createdAt': DateTime.now(),
        'isActive': true,
      });

      _append('OK: Đã tạo/cập nhật admin trong customers/admin');
      _append('Đăng nhập bằng: $email / $password');
    } catch (e) {
      _append('Lỗi: ${friendlyFirebaseError(e)}');
      if (e is FirebaseException) {
        _append('FirebaseException: code=${e.code} message=${e.message}');
      }
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.firebaseReady) {
      return const Scaffold(
        body: Center(
          child: Text('Firebase chưa được cấu hình. Hãy chạy flutterfire configure trước.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Tạo tài khoản Admin')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Nhấn nút để tạo tài khoản admin trong Firestore:'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _busy ? null : _createAdmin,
              child: _busy
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Tạo admin (admin@gmail.com / 123)'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(_log.isEmpty ? 'Chưa có log' : _log),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
