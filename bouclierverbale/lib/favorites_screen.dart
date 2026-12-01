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
          final favorites = <Widget>[];
          for (final domain in domains) {
            for (final module in domain.modules) {
              for (final scenario in module.scenarios) {
                final id = scenarioFavoriteId(scenario);
                if (progress.isFavorite(id)) {
                  favorites.add(
                    Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(scenario.temperedOption.text),
                        subtitle: Text(
                          '${domain.title} · ${module.title} · Réponse de scénario',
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
                        subtitle: Text(
                          '${domain.title} · ${module.title} · Phrase prête à l’emploi',
                        ),
                        trailing: FavoriteButton(progress: progress, id: id),
                      ),
                    ),
                  );
                }
              }
            }
          }
          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      size: 56,
                      color: Color(0xFF25766E),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Aucun favori pour le moment. Ajoutez une réponse ou une '
                      'phrase depuis un module.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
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
                  return ListView(
                    padding: const EdgeInsets.all(padding),
                    children: [
                      Wrap(
                        spacing: gap,
                        runSpacing: 4,
                        children: [
                          for (final favorite in favorites)
                            SizedBox(width: cardWidth, child: favorite),
                        ],
                      ),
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
