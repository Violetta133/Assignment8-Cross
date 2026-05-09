import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_router.dart';
import 'firebase/firebase_bootstrap.dart';
import 'firebase_options.dart';
import 'providers.dart';
import 'utils/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPrefs = await SharedPreferences.getInstance();
  final firebaseBootstrap = await _initializeFirebase();

  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(sharedPrefs),
        firebaseBootstrapProvider.overrideWithValue(firebaseBootstrap),
      ],
      child: const VioCoffeeApp(),
    ),
  );
}

Future<FirebaseBootstrapResult> _initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return const FirebaseBootstrapResult(
      isInitialized: true,
      message: 'Cloud Firestore is connected.',
    );
  } catch (error) {
    return FirebaseBootstrapResult(
      isInitialized: false,
      message: 'Cloud Firestore is unavailable: $error',
    );
  }
}

class VioCoffeeApp extends ConsumerWidget {
  const VioCoffeeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final isDarkMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Coffee Journal',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: kCream,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: kTextDark,
          iconTheme: IconThemeData(color: kTextDark),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kDarkBackground,
        cardColor: kDarkSurface,
        canvasColor: kDarkBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: kDarkTextPrimary,
          iconTheme: IconThemeData(color: kDarkTextPrimary),
        ),
        iconTheme: const IconThemeData(color: kDarkTextPrimary),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: kDarkTextPrimary),
          bodyMedium: TextStyle(color: kDarkTextPrimary),
          titleLarge: TextStyle(color: kDarkTextPrimary),
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: kDarkSurface,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: kDarkSurface,
          hintStyle: const TextStyle(color: kDarkTextSecondary),
          labelStyle: const TextStyle(color: kDarkTextSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kDarkBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kDarkBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: kCaramel),
          ),
        ),
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
