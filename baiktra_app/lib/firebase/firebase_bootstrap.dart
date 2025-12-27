import 'package:firebase_core/firebase_core.dart';

import '../data/services/session_service.dart';
import 'firebase_options.dart';

class FirebaseBootstrap {
  static bool _initialized = false;

  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options.projectId == 'REPLACE_ME') {
      throw StateError(
        'Firebase chưa được cấu hình. Hãy chạy flutterfire configure và thay thế lib/firebase/firebase_options.dart',
      );
    }
    await Firebase.initializeApp(options: options);
    _initialized = true;
  }

  static Future<bool> isLoggedIn() async {
    final session = SessionService();
    final customerId = await session.getCustomerId();
    return customerId != null && customerId.isNotEmpty;
  }
}
