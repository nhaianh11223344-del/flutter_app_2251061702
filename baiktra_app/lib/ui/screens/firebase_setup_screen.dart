import 'package:flutter/material.dart';

class FirebaseSetupScreen extends StatelessWidget {
  final Object? error;

  const FirebaseSetupScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cấu hình Firebase')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'App cần Firebase (Firestore) để chạy đúng theo đề.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text('Làm nhanh:'),
            const SizedBox(height: 8),
            const Text('1) dart pub global activate flutterfire_cli'),
            const Text('2) flutterfire configure'),
            const Text('3) Replace file: lib/firebase/firebase_options.dart'),
            const SizedBox(height: 12),
            if (error != null)
              Text(
                'Chi tiết lỗi: $error',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
    );
  }
}
