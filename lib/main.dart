import 'package:battery_app/nothing/login_screen.dart';
import 'package:battery_app/nothing/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jlxfvvtlksdrzfarttgw.supabase.co',
    publishableKey: 'sb_publishable_fu7YJjo2zwz08WPHpun-3g_hZZKbx-7',
  );

  runApp(const BatteryApp());
}

class BatteryApp extends StatelessWidget {
  const BatteryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {'/login': (_) => const LoginScreen()},
    );
  }
}
