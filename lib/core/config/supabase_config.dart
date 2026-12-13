import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Centralized Supabase environment configuration.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static Future<void> initializeIfConfigured() async {
    if (!isConfigured) {
      debugPrint(
        'SupabaseConfig: SUPABASE_URL / SUPABASE_ANON_KEY not set. '
        'Running without active Supabase connection.',
      );
      return;
    }

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }
}
