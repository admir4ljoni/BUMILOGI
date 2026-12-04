import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'api.dart';
import 'auth.dart';
import 'screens/classrooms.dart';
import 'screens/login.dart';
import 'screens/splash.dart';
import 'theme.dart';

// Set at build time: --dart-define=API_URL=http://<laptop LAN IP>:3000 or https://bumilogi.vercel.app
const apiUrl = String.fromEnvironment('API_URL');

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  if (apiUrl.isEmpty) {
    throw StateError('API_URL is missing: run with --dart-define=API_URL=...');
  }
  WidgetsFlutterBinding.ensureInitialized();
  // White status bar with dark icons on screens without an app bar (Masuk), like the rest.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: AppColors.white, statusBarIconBrightness: Brightness.dark),
  );

  final auth = AuthState(Api(apiUrl));
  await auth.load(); // the saved token decides the first screen, so there's no login flash
  if (auth.signedIn) auth.checkSession(); // not awaited: never block startup on the network

  // Signing in or out swaps the home screen; also drop any screens pushed on top of it
  // (Daftar over Masuk, Akun over Kelas saya).
  var wasSignedIn = auth.signedIn;
  auth.addListener(() {
    if (auth.signedIn == wasSignedIn) return;
    wasSignedIn = auth.signedIn;
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
  });

  runApp(GuruApp(auth: auth));
}

class GuruApp extends StatelessWidget {
  const GuruApp({super.key, required this.auth});

  final AuthState auth;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp(
        title: 'BUMILOGI Guru',
        navigatorKey: navigatorKey,
        theme: buildTheme(),
        debugShowCheckedModeBanner: false,
        builder: (context, child) => Splash(child: child!),
        home: const _Home(),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<AuthState, bool>((auth) => auth.signedIn);
    return signedIn ? const ClassroomsScreen() : const LoginScreen();
  }
}
