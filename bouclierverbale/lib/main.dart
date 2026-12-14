import 'package:flutter/material.dart';

import 'app_lock.dart';
import 'auth.dart';
import 'domain_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'information_screen.dart';
import 'private_notes_screen.dart';
import 'progress.dart';
import 'scenarios.dart';
import 'search_screen.dart';
import 'shield_merge_game.dart';
import 'shield_merge_screen.dart';

void main() {
  runApp(const MyApp(duelSeconds: 60));
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.store,
    this.lockStore,
    this.duelSeconds,
    this.authClient,
  });

  final ProgressStore? store;
  final ProgressStore? lockStore;
  final int? duelSeconds;
  final AuthClient? authClient;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final ProgressController progress;
  late final AppLockController lock;
  late final AuthController auth;
  late Future<void> loading;

  @override
  void initState() {
    super.initState();
    progress = ProgressController(
      widget.store ?? LocalProgressStore(),
      duelSeconds: widget.duelSeconds,
    );
    lock = AppLockController(
      widget.lockStore ??
          (widget.store == null ? LocalLockStore() : InMemoryLockStore()),
    );
    auth = AuthController(
      widget.authClient ??
          (widget.store == null && requireLogin
              ? const HttpAuthClient()
              : const SignedInAuthClient()),
    );
    loading = _load();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _load() async {
    await lock.load();
    await progress.load();
    await auth.load();
  }

  Future<void> _eraseAll() async {
    await progress.eraseAll();
    await LocalShieldMergeStore().write('[]');
    await lock.removePin();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      lock.lock();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    progress.dispose();
    lock.dispose();
    auth.dispose();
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
      builder: (context, child) => AuthScope(
        controller: auth,
        child: AppLockScope(
          controller: lock,
          child: ListenableBuilder(
            listenable: lock,
            builder: (context, _) => Stack(
              children: [
                Offstage(offstage: lock.locked, child: child),
                if (lock.locked)
                  Positioned.fill(
                    child: HeroControllerScope.none(
                      child: Navigator(
                        onGenerateRoute: (_) => MaterialPageRoute<void>(
                          builder: (context) => LockScreen(
                            controller: lock,
                            onEraseAll: _eraseAll,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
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
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (context) => FutureBuilder<void>(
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
                            loading = _load();
                          });
                        },
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return _screenFor(settings.name);
          },
        ),
      ),
    );
  }

  Widget _screenFor(String? name) => switch (name) {
    '/favoris' => FavoritesScreen(progress: progress),
    '/confidences' => PrivateNotesScreen(progress: progress),
    '/fusion' => const ShieldMergeScreen(),
    '/recherche' => SearchScreen(progress: progress),
    '/aide' => InformationScreen(
      progress: progress,
      onEraseAll: () async {
        await progress.eraseAll();
        await LocalShieldMergeStore().write('[]');
      },
    ),
    _ when _domainIndex(name) != null => AuthGate(
      child: DomainScreen(
        domain: domains[_domainIndex(name)!],
        progress: progress,
      ),
    ),
    _ => HomeScreen(progress: progress),
  };

  int? _domainIndex(String? name) {
    final match = RegExp(r'^/domaine-(\d+)$').firstMatch(name ?? '');
    final index = match == null ? null : int.parse(match.group(1)!);
    return index != null && index < domains.length ? index : null;
  }
}
