import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'services/supabase/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load environment variables
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("CRITICAL: Could not load .env file: $e");
    // Usitupe error hapa ili kuruhusu App kuanza hata kama config haijakaa sawa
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


