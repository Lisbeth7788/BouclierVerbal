import 'package:flutter/material.dart';

import 'module_screen.dart';
import 'progress.dart';
import 'scenarios.dart';

String _normalize(String value) {
  const accents = 'àáâäãåçéèêëíìîïñóòôöõúùûüýÿœæ';
  const plain = 'aaaaaaceeeeiiiinooooouuuuyyoa';
  return value.toLowerCase().split('').map((character) {
    final index = accents.indexOf(character);
    return index < 0 ? character : plain[index];
  }).join();
}

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.progress});

  final ProgressController progress;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final terms = _normalize(query).trim().split(RegExp(r'\s+'));
    final hasQuery = query.trim().isNotEmpty;
    final matches = <Widget>[];
    if (hasQuery) {
      for (final domain in domains) {
        for (final module in domain.modules) {
          for (var index = 0; index < module.scenarios.length; index++) {
            final scenario = module.scenarios[index];
            final text = _normalize(
              '${domain.title} ${module.title} ${scenario.situation}',
            );
            if (terms.every(text.contains)) {
              matches.add(
                Card(
                  child: ListTile(
                    title: Text(scenario.situation),
                    subtitle: Text(
                      '${domain.title} · ${module.title} · Scénario ${index + 1}',
                    ),
                    trailing: const Icon(Icons.arrow_forward_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => ModuleScreen(
                          module: module,
                          progress: widget.progress,
                          initialScenarioIndex: index,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          }
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rechercher un scénario')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: TextField(
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Rechercher par mot-clé',
                    hintText: 'Ex. travail, moquerie, voisin…',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
              ),
              Expanded(
                child: !hasQuery
                    ? const Center(
                        child: Text('Saisissez un mot-clé pour commencer.'),
                      )
                    : matches.isEmpty
                    ? const Center(child: Text('Aucun scénario trouvé.'))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        children: matches,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
