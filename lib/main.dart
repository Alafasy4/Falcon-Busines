import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'services/supabase/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 0. Tumia database ya web kama app inaendeshwa kwenye browser
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // 1. Load environment variables with safety for Web/missing assets
  try {
    await dotenv.load(fileName: "env");
  } catch (_) {
    // Hatupigi kelele hapa kwa sababu tunaweza kuwa tunatumia --dart-define
  }

  // 2. Initialize Supabase with error handling
  try {
    await SupabaseService.initialize();
  } catch (e) {
    debugPrint("CRITICAL: Supabase Initialization Failed: $e");
  }

  runApp(
    const ProviderScope(
      child: App(),
    ),
  );
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Falcon Business',
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}