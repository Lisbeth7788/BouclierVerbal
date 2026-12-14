import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progress.dart';

class LocalLockStore implements ProgressStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'bouclier_verbal_lock_v1';

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String value) => _preferences.setString(_key, value);
}

class InMemoryLockStore implements ProgressStore {
  String? _value;

  @override
  Future<String?> read() async => _value;

  @override
  Future<void> write(String value) async => _value = value;
}

/// Verrouillage local par code : il décourage un accès occasionnel à
/// l'appareil, mais ne chiffre pas les données enregistrées.
class AppLockController extends ChangeNotifier {
  AppLockController(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  static const maxFailures = 5;
  static const lockoutDuration = Duration(seconds: 30);
  static final _pinPattern = RegExp(r'^\d{4,8}$');

  final ProgressStore _store;
  final DateTime Function() _clock;
  String? _salt;
  String? _hash;
  bool _unlocked = false;
  int _failures = 0;
  DateTime? _lockedUntil;

  bool get enabled => _hash != null;
  bool get locked => enabled && !_unlocked;

  Duration get lockoutRemaining {
    final until = _lockedUntil;
    if (until == null) return Duration.zero;
    final remaining = until.difference(_clock());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  static bool isValidPin(String pin) => _pinPattern.hasMatch(pin);

  static String _digest(String salt, String pin) {
    List<int> value = utf8.encode('$salt:$pin');
    for (var i = 0; i < 2000; i++) {
      value = sha256.convert(value).bytes;
    }
    return base64Url.encode(value);
  }

  Future<void> load() async {
    final value = await _store.read();
    if (value == null) return;
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Verrouillage invalide');
    }
    if (decoded.isEmpty) return;
    if (decoded['salt'] is! String || decoded['hash'] is! String) {
      throw const FormatException('Verrouillage invalide');
    }
    _salt = decoded['salt'] as String;
    _hash = decoded['hash'] as String;
    _unlocked = false;
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('Le code doit contenir de 4 à 8 chiffres.');
    }
    final random = Random.secure();
    final salt = base64Url.encode(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    final hash = _digest(salt, pin);
    await _store.write(jsonEncode({'salt': salt, 'hash': hash}));
    _salt = salt;
    _hash = hash;
    _unlocked = true;
    _failures = 0;
    _lockedUntil = null;
    notifyListeners();
  }

  Future<void> removePin() async {
    await _store.write(jsonEncode(<String, String>{}));
    _salt = null;
    _hash = null;
    _unlocked = false;
    _failures = 0;
    _lockedUntil = null;
    notifyListeners();
  }

  bool unlock(String pin) {
    if (!enabled) return true;
    if (lockoutRemaining > Duration.zero) return false;
    if (_digest(_salt!, pin) == _hash) {
      _unlocked = true;
      _failures = 0;
      _lockedUntil = null;
      notifyListeners();
      return true;
    }
    _failures++;
    if (_failures >= maxFailures) {
      _failures = 0;
      _lockedUntil = _clock().add(lockoutDuration);
    }
    notifyListeners();
    return false;
  }

  void lock() {
    if (!enabled || !_unlocked) return;
    _unlocked = false;
    notifyListeners();
  }
}

class AppLockScope extends InheritedNotifier<AppLockController> {
  const AppLockScope({
    super.key,
    required AppLockController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLockController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLockScope>()?.notifier;
}

class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.controller,
    required this.onEraseAll,
  });

  final AppLockController controller;
  final Future<void> Function() onEraseAll;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pin = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _submit() {
    final remaining = widget.controller.lockoutRemaining;
    if (remaining > Duration.zero) {
      setState(() => _error = 'Trop d’essais. Réessayez dans un instant.');
      return;
    }
    if (!widget.controller.unlock(_pin.text)) {
      _pin.clear();
      setState(() {
        _error = widget.controller.lockoutRemaining > Duration.zero
            ? 'Trop d’essais. Réessayez dans un instant.'
            : 'Code incorrect.';
      });
    }
  }

  Future<void> _forgot() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Code oublié ?'),
        content: const Text(
          'Pour protéger vos confidences, la seule solution est de tout '
          'effacer : score, favoris, confidences et boucliers. Cette action '
          'est définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Tout effacer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.onEraseAll();
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Impossible d’effacer les données.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(
                Icons.lock_rounded,
                size: 56,
                color: Color(0xFFFFC857),
              ),
              const SizedBox(height: 12),
              Text(
                'Bouclier Verbal',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              const Text('Entrez votre code.', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              TextField(
                controller: _pin,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                maxLength: 8,
                decoration: InputDecoration(
                  labelText: 'Code',
                  errorText: _error,
                  counterText: '',
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _submit,
                child: const Text('Déverrouiller'),
              ),
              TextButton(
                onPressed: _forgot,
                child: const Text('Code oublié ?'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
