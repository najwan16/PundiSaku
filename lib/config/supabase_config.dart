import 'package:flutter/foundation.dart';

class SupabaseConfig {
  const SupabaseConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static String get redirectUrl {
    if (kIsWeb) {
      return Uri.base.origin;
    }

    return 'io.supabase.pundisaku://login-callback/';
  }

  static void validate() {
    if (url.isEmpty || publishableKey.isEmpty) {
      throw StateError(
        'Supabase belum dikonfigurasi. Jalankan dengan '
        '--dart-define=SUPABASE_URL=... dan '
        '--dart-define=SUPABASE_PUBLISHABLE_KEY=...',
      );
    }
  }
}
