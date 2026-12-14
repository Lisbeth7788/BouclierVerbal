import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'progress.dart';

void main() {
  runApp(const MyApp(duelSeconds: 20));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.store, this.duelSeconds});

  final ProgressStore? store;
  final int? duelSeconds;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ProgressController progress;
  late Future<void> loading;

  @override
  void initState() {
    super.initState();
    progress = ProgressController(
      widget.store ?? LocalProgressStore(),
      duelSeconds: widget.duelSeconds,
    );
    loading = progress.load();
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = ThemeData.dark(useMaterial3: true).textTheme;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF6C5CE7),
      brightness: Brightness.dark,
      primary: const Color(0xFFFFC857),
      onPrimary: const Color(0xFF2B1D00),
      secondary: const Color(0xFF4DE1C1),
      surface: const Color(0xFF120E2B),
      onSurface: const Color(0xFFF4F1FF),
    );
    return MaterialApp(
      title: 'Bouclier Verbal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        textTheme: textTheme.copyWith(
          headlineSmall: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
          titleLarge: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
          titleMedium: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.3,
          ),
          bodyLarge: textTheme.bodyLarge?.copyWith(height: 1.45),
          bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.45),
          bodySmall: textTheme.bodySmall?.copyWith(height: 1.4),
        ),
        scaffoldBackgroundColor: const Color(0xFF120E2B),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF120E2B),
          foregroundColor: Color(0xFFF4F1FF),
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFFF4F1FF),
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF241C52),
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF5B49C9), width: 2),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF241C52),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: const Color(0xFF2B1D00),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFF4F1FF),
            backgroundColor: const Color(0xFF241C52),
            side: const BorderSide(color: Color(0xFF8B7BFF), width: 2),
            padding: const EdgeInsets.all(14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: FutureBuilder<void>(
        future: loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Impossible de charger votre progression.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          loading = progress.load();
                        });
                      },
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            );
          }
          return HomeScreen(progress: progress);
        },
      ),
    );
  }
}
