import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validate();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  runApp(const PundiSakuApp());
}

class PundiSakuApp extends StatelessWidget {
  const PundiSakuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PundiSaku',
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}
