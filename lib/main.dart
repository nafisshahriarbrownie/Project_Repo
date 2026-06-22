import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth/loginPage.dart';
import 'auth/resetPasswordPage.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hpobadmpkchqxsglskqc.supabase.co',
    anonKey: 'sb_publishable_vaXbvYT7c1oA3UJS0CXdUg_DWFPZxdd',
  );

  runApp(const JoromApp());
}

class JoromApp extends StatefulWidget {
  const JoromApp({super.key});

  @override
  State<JoromApp> createState() => _JoromAppState();
}

class _JoromAppState extends State<JoromApp> {
  StreamSubscription<AuthState>? authSubscription;

  @override
  void initState() {
    super.initState();

    authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen(
      (data) {
        final event = data.event;

        if (event == AuthChangeEvent.passwordRecovery) {
          navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => const ResetPasswordPage(),
            ),
            (route) => false,
          );
        }
      },
    );
  }

  @override
  void dispose() {
    authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Jorom',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFCFCFA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B5A2A),
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const LoginPage(),
      routes: {
        '/reset-password': (context) => const ResetPasswordPage(),
      },
    );
  }
}