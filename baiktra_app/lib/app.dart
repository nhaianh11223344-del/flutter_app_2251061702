import 'package:flutter/material.dart';

import 'firebase/firebase_bootstrap.dart';
import 'ui/screens/firebase_setup_screen.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/product_list_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = FirebaseBootstrap.ensureInitialized();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BaikTra App',
      theme: ThemeData(useMaterial3: true),
      home: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return FirebaseSetupScreen(error: snapshot.error);
          }
          return const _Entry();
        },
      ),
    );
  }
}

class _Entry extends StatefulWidget {
  const _Entry();

  @override
  State<_Entry> createState() => _EntryState();
}

class _EntryState extends State<_Entry> {
  @override
  Widget build(BuildContext context) {
    return const _EntryBody();
  }
}

class _EntryBody extends StatelessWidget {
  const _EntryBody();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: FirebaseBootstrap.isLoggedIn(),
      builder: (context, snapshot) {
        final loggedIn = snapshot.data ?? false;
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return loggedIn ? const ProductListScreen() : const LoginScreen();
      },
    );
  }
}
