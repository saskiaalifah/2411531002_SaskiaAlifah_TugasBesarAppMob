import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/widgets/auth_gate.dart';
import 'firebase_options.dart';
import 'providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final settings = SettingsProvider();
  await settings.load();
  runApp(
    ChangeNotifierProvider.value(value: settings, child: const PlayTrackApp()),
  );
}

class PlayTrackApp extends StatelessWidget {
  const PlayTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Katalog grid/list tidak perlu membangun ulang MaterialApp dan gerbang
    // sesi. Hanya perubahan tema yang memerlukan rebuild aplikasi bagian atas.
    final themeMode = context.select<SettingsProvider, ThemeMode>(
      (settings) => settings.themeMode,
    );
    return MaterialApp(
      title: 'PlayTrack 1002',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const AuthGate(key: ValueKey('playtrack-auth-gate')),
    );
  }
}
