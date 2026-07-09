import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'homepage.dart';
import 'theme_manager.dart';
import 'notification_service.dart';
import 'lock_screen.dart'; // ADD THIS

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();

  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Check if app lock is enabled before deciding what to show
  final prefs = await SharedPreferences.getInstance();
  final appLockEnabled = prefs.getBool('app_lock_enabled') ?? false;

  runApp(MyApp(appLockEnabled: appLockEnabled));
}

class MyApp extends StatelessWidget {
  final bool appLockEnabled;
  const MyApp({super.key, required this.appLockEnabled});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.amber[700],
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.amber[700],
            brightness: Brightness.dark,
          ),
          // Wrap MainScreen in LockScreen only if enabled
          home: appLockEnabled
              ? LockScreen(child: const MainScreen())
              : const MainScreen(),
        );
      },
    );
  }
}