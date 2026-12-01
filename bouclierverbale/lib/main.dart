import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'progress.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.store});

  final ProgressStore? store;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ProgressController progress;
  late Future<void> loading;

  @override
  void initState() {
    super.initState();
    progress = ProgressController(widget.store ?? LocalProgressStore());
    loading = progress.load();
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = ThemeData.light(useMaterial3: true).textTheme;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF15695E),
      primary: const Color(0xFF15695E),
      secondary: const Color(0xFF25766E),
      surface: const Color(0xFFFAFCFB),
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
        scaffoldBackgroundColor: const Color(0xFFFAFCFB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFAFCFB),
          foregroundColor: Color(0xFF203A35),
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF203A35),
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFDFF1EB),
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFBBDCD2)),
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFFDFF1EB),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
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
