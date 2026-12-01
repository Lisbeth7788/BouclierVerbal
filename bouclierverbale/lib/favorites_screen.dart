import 'package:flutter/material.dart';

import 'favorite_button.dart';
import 'progress.dart';
import 'scenarios.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: AnimatedBuilder(
        animation: progress,
        builder: (context, child) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const padding = 24.0;
                  const gap = 16.0;
                  final width = constraints.maxWidth - 2 * padding;
                  final columns =
                      width >= 760 &&
                          MediaQuery.textScalerOf(context).scale(1) <= 1.2
                      ? 2
                      : 1;
                  final cardWidth = (width - gap * (columns - 1)) / columns;
                  final sections = <Widget>[];
                  for (final domain in domains) {
                    final themes = <Widget>[];
                    for (final module in domain.modules) {
                      final favorites = <Widget>[];
                      for (final scenario in module.scenarios) {
                        final id = scenarioFavoriteId(scenario);
                        if (progress.isFavorite(id)) {
                          favorites.add(
                            Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                title: Text(scenario.temperedOption.text),
                                subtitle: Text(
                                  'Réponse de scénario\n${scenario.situation}',
                                ),
                                trailing: FavoriteButton(progress: progress, id: id),
                              ),
                            ),
                          );
                        }
                      }
                      for (final phrase in module.phrases) {
                        final id = phraseFavoriteId(phrase);
                        if (progress.isFavorite(id)) {
                          favorites.add(
                            Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                title: Text(phrase.text),
                                subtitle: const Text('Phrase prête à l’emploi'),
                                trailing: FavoriteButton(progress: progress, id: id),
                              ),
                            ),
                          );
                        }
                      }
                      if (favorites.isNotEmpty) {
                        themes.addAll([
                          const SizedBox(height: 12),
                          Semantics(
                            header: true,
                            child: Text(
                              module.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: gap,
                            runSpacing: 4,
                            children: [
                              for (final favorite in favorites)
                                SizedBox(width: cardWidth, child: favorite),
                            ],
                          ),
                        ]);
                      }
                    }
                    if (themes.isNotEmpty) {
                      sections.addAll([
                        const SizedBox(height: 24),
                        Semantics(
                          header: true,
                          child: Text(
                            domain.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        ...themes,
                      ]);
                    }
                  }
                  if (sections.isEmpty) {
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              size: 56,
                              color: Color(0xFF25766E),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Aucun favori pour le moment',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Ajoutez une réponse ou une phrase depuis un thème '
                              'pour la retrouver ici.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(padding),
                    children: [
                      const Text(
                        'Vos réponses et phrases enregistrées, classées '
                        'par domaine et par thème.',
                        textAlign: TextAlign.center,
                      ),
                      ...sections,
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
