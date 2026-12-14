import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'progress.dart';
import 'shield_merge_content.dart';

class LocalShieldMergeStore implements ProgressStore {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'bouclier_verbal_shield_merge_v1';

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String value) => _preferences.setString(_key, value);
}

class ShieldMergeGame extends StatefulWidget {
  const ShieldMergeGame({super.key, this.store});

  final ProgressStore? store;

  @override
  State<ShieldMergeGame> createState() => _ShieldMergeGameState();
}

class _ShieldMergeGameState extends State<ShieldMergeGame> {
  late final ProgressStore _store;
  List<int> _levels = [];
  int? _selected;
  bool _loading = true;
  bool _loadFailed = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? LocalShieldMergeStore();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
      _error = null;
    });
    try {
      final saved = await _store.read();
      final decoded = saved == null ? <dynamic>[] : jsonDecode(saved);
      if (decoded is! List ||
          !decoded.every((level) => level is int && level > 0)) {
        throw const FormatException('Données de fusion invalides');
      }
      if (!mounted) return;
      setState(() {
        _levels = decoded.cast<int>();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de charger les boucliers.';
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  Future<void> _save(List<int> levels) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _store.write(jsonEncode(levels));
      if (!mounted) return;
      setState(() {
        _levels = levels;
        _selected = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Impossible de sauvegarder les boucliers. Réessayez.';
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _select(int index) {
    final selected = _selected;
    if (selected == null || selected == index) {
      setState(() {
        _selected = selected == index ? null : index;
        _error = null;
      });
      return;
    }
    if (_levels[selected] != _levels[index]) {
      setState(() {
        _error = 'Choisissez deux boucliers de même niveau.';
      });
      return;
    }
    final levels = [..._levels];
    levels[selected]++;
    levels.removeAt(index);
    _save(levels);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_error!),
          TextButton(onPressed: _load, child: const Text('Réessayer')),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fusion de boucliers',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        const Text(
          'Sélectionnez deux parades de même niveau pour les fusionner en une riposte plus élaborée.',
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _saving ? null : () => _save([..._levels, 1]),
          icon: const Icon(Icons.add),
          label: const Text('Ajouter une parade de base'),
        ),
        if (_saving) const LinearProgressIndicator(),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Semantics(liveRegion: true, child: Text(_error!)),
        ],
        const SizedBox(height: 12),
        if (_levels.isEmpty)
          const Text('Ajoutez des boucliers pour commencer.')
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var index = 0; index < _levels.length; index++)
                Semantics(
                  selected: _selected == index,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: OutlinedButton(
                      key: ValueKey('shield-$index'),
                      onPressed: _saving ? null : () => _select(index),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Column(
                          key: ValueKey(
                            '${_levels[index]}-${_selected == index}',
                          ),
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _selected == index
                                      ? Icons.check_circle
                                      : Icons.shield,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text('Niveau ${_levels[index]}'),
                              ],
                            ),
                            Text(
                              shieldTitle(_levels[index]),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text('« ${shieldPhrase(_levels[index])} »'),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
