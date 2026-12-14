import 'package:flutter/material.dart';

import 'favorite_button.dart';
import 'game_widgets.dart';
import 'progress.dart';
import 'scenarios.dart';

class _FavoriteBadge extends StatelessWidget {
  const _FavoriteBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.55)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}

class _FavoriteTile extends StatefulWidget {
  const _FavoriteTile({
    required this.progress,
    required this.id,
    required this.color,
    required this.icon,
    required this.title,
    required this.details,
  });

  final ProgressController progress;
  final String id;
  final Color color;
  final IconData icon;
  final String title;
  final List<(String, String)> details;

  @override
  State<_FavoriteTile> createState() => _FavoriteTileState();
}

class _FavoriteTileState extends State<_FavoriteTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return GameCard(
      accent: widget.color,
      trailing: null,
      onTap: () => setState(() => _open = !_open),
      title: Column(
        children: [
          _FavoriteBadge(icon: widget.icon, color: widget.color),
          const SizedBox(height: 10),
          Text(widget.title, textAlign: TextAlign.center),
        ],
      ),
      subtitle: Column(
        children: [
          if (_open)
            for (final (label, text) in widget.details) ...[
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: widget.color,
                ),
              ),
              Text(text, textAlign: TextAlign.center),
            ],
          FavoriteButton(progress: widget.progress, id: widget.id),
        ],
      ),
    );
  }
}

class _DomainSection extends StatefulWidget {
  const _DomainSection({
    required this.color,
    required this.icon,
    required this.title,
    required this.count,
    required this.themes,
  });

  final Color color;
  final IconData icon;
  final String title;
  final int count;
  final List<Widget> themes;

  @override
  State<_DomainSection> createState() => _DomainSectionState();
}

class _DomainSectionState extends State<_DomainSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GameCard(
      accent: widget.color,
      trailing: null,
      onTap: () => setState(() => _open = !_open),
      title: Column(
        children: [
          _FavoriteBadge(icon: widget.icon, color: widget.color),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${widget.count} favori${widget.count == 1 ? '' : 's'}',
              style: textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ],
      ),
      subtitle: _open ? Column(children: widget.themes) : null,
    );
  }
}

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
                  for (final (domainIndex, domain) in domains.indexed) {
                    final color =
                        domainColors[domainIndex % domainColors.length];
                    final themes = <Widget>[];
                    var domainCount = 0;
                    for (final module in domain.modules) {
                      final favorites = <Widget>[];
                      for (final scenario in module.scenarios) {
                        final id = scenarioFavoriteId(scenario);
                        if (progress.isFavorite(id)) {
                          favorites.add(
                            _FavoriteTile(
                              progress: progress,
                              id: id,
                              color: color,
                              icon: Icons.format_quote_rounded,
                              title: 'Scénario · ${module.title}',
                              details: [
                                ('Critique', scenario.situation),
                                ('Retour', scenario.temperedOption.text),
                              ],
                            ),
                          );
                        }
                      }
                      for (final phrase in module.phrases) {
                        final id = phraseFavoriteId(phrase);
                        if (progress.isFavorite(id)) {
                          favorites.add(
                            _FavoriteTile(
                              progress: progress,
                              id: id,
                              color: color,
                              icon: Icons.chat_bubble_rounded,
                              title: 'Phrase · ${module.title}',
                              details: [('Retour', phrase.text)],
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
                      _DomainSection(
                        color: color,
                        icon: domain.icon,
                        title: domain.title,
                        count: domainCount,
                        themes: themes,
                      ),
                    );
                  }
                  final columns =
                      MediaQuery.textScalerOf(context).scale(1) > 1.2
                      ? 1
                      : constraints.maxWidth >= 1000
                      ? 3
                      : constraints.maxWidth >= 640
                      ? 2
                      : 1;
                  final cardWidth =
                      (constraints.maxWidth -
                          padding * 2 -
                          gap * (columns - 1)) /
                      columns;
                  return ListView(
                    padding: const EdgeInsets.all(padding),
                    children: [
                      const Text(
                        'Retrouvez vos réponses et phrases favorites par '
                        'domaine et par thème.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final section in sections)
                            SizedBox(width: cardWidth, child: section),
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
