import 'package:acadex/app/app.dart';
import 'package:acadex/core/config/supabase_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initializeIfConfigured();
  await SupabaseConfig.initializeIfConfigured();
  runApp(
    const ProviderScope(
      child: AcadexApp(),
    ),
  );
}
