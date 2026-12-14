import 'package:flutter/material.dart';

import 'favorite_button.dart';
import 'game_widgets.dart';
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
                  final sections = <Widget>[];
                  for (final domain in domains) {
                    final themes = <Widget>[];
                    var domainCount = 0;
                    for (final module in domain.modules) {
                      final favorites = <Widget>[];
                      for (final scenario in module.scenarios) {
                        final id = scenarioFavoriteId(scenario);
                        if (progress.isFavorite(id)) {
                          favorites.add(
                            GameCard(
                              accent: const Color(0xFFFF6B8B),
                              leading: const Icon(
                                Icons.format_quote_rounded,
                                color: Color(0xFFFF6B8B),
                              ),
                              title: Text(scenario.temperedOption.text),
                              subtitle: Text(
                                'Réponse de scénario\n${scenario.situation}',
                              ),
                              trailing: FavoriteButton(
                                progress: progress,
                                id: id,
                              ),
                            ),
                          );
                        }
                      }
                      for (final phrase in module.phrases) {
                        final id = phraseFavoriteId(phrase);
                        if (progress.isFavorite(id)) {
                          favorites.add(
                            GameCard(
                              accent: const Color(0xFF4DE1C1),
                              leading: const Icon(
                                Icons.chat_bubble_rounded,
                                color: Color(0xFF4DE1C1),
                              ),
                              title: Text(phrase.text),
                              subtitle: const Text('Phrase prête à l’emploi'),
                              trailing: FavoriteButton(
                                progress: progress,
                                id: id,
                              ),
                            ),
                          );
                        }
                      }
                      domainCount += favorites.length;
                      themes.add(
                        ExpansionTile(
                          key: PageStorageKey('favorites-theme:${module.id}'),
                          initiallyExpanded: favorites.isNotEmpty,
                          title: Text(module.title),
                          subtitle: Text(
                            '${favorites.length} favori${favorites.length == 1 ? '' : 's'}',
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            12,
                            0,
                            12,
                            12,
                          ),
                          children: [
                            if (favorites.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(
                                  'Aucun favori dans ce thème. Ajoutez une '
                                  'réponse ou une phrase depuis le thème.',
                                  textAlign: TextAlign.center,
                                ),
                              )
                            else
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final width = constraints.maxWidth;
                                  final columns =
                                      width >= 760 &&
                                          MediaQuery.textScalerOf(context)
                                                  .scale(1) <=
                                              1.2
                                      ? 2
                                      : 1;
                                  final cardWidth =
                                      (width - gap * (columns - 1)) / columns;
                                  return Wrap(
                                    spacing: gap,
                                    runSpacing: 4,
                                    children: [
                                      for (final favorite in favorites)
                                        SizedBox(
                                          width: cardWidth,
                                          child: favorite,
                                        ),
                                    ],
                                  );
                                },
                              ),
                          ],
                        ),
                      );
                    }
                    sections.add(
                      Card(
                        child: ExpansionTile(
                          key: PageStorageKey(
                            'favorites-domain:${domain.title}',
                          ),
                          initiallyExpanded: domainCount > 0,
                          title: Text(domain.title),
                          subtitle: Text(
                            '$domainCount favori${domainCount == 1 ? '' : 's'}',
                          ),
                          children: themes,
                        ),
                      ),
                    );
                  }
                  return ListView(
                    padding: const EdgeInsets.all(padding),
                    children: [
                      const Text(
                        'Choisissez un domaine, puis un thème pour retrouver '
                        'vos réponses et phrases favorites. Ajoutez des favoris '
                        'depuis les thèmes.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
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
