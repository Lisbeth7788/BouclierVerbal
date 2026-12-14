import 'package:flutter/material.dart';

import 'adaptive_columns.dart';
import 'domain_screen.dart';
import 'favorites_screen.dart';
import 'game_widgets.dart';
import 'information_screen.dart';
import 'league.dart';
import 'private_notes_screen.dart';
import 'progress.dart';
import 'scenarios.dart';
import 'search_screen.dart';
import 'shield_merge_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = modules.fold<int>(
      0,
      (count, module) => count + module.scenarios.length,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shield_rounded, color: Color(0xFFFFC857)),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'Bouclier Verbal',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Rechercher un scénario',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => SearchScreen(progress: progress),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Aide et informations',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const InformationScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, child) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3B2D80), Color(0xFF7B3FE4)],
                    ),
                    image: const DecorationImage(
                      image: AssetImage('assets/ocean-pexels-4628206.jpg'),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Color(0xCC1A1040),
                        BlendMode.srcOver,
                      ),
                    ),
                    border: Border.all(
                      color: const Color(0xFFFFC857),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'UN PAS À LA FOIS',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFFFC857),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Votre voix mérite sa place.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Entraînez-vous à répondre avec calme et assurance. '
                        'Chaque petit pas compte.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFFEDE8FF),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Votre espace',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFF4F1FF),
                  ),
                ),
                const SizedBox(height: 8),
                AdaptiveColumns(
                  breakpoint: 560,
                  leadingFlex: 3,
                  trailingFlex: 2,
                  leading: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  GameAvatar(
                                    mood: progress.shield >= 70
                                        ? AvatarMood.happy
                                        : progress.shield >= 30
                                        ? AvatarMood.calm
                                        : progress.shield > 0
                                        ? AvatarMood.worried
                                        : AvatarMood.sad,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Votre progression',
                                          style: theme.textTheme.labelLarge,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Score : ${progress.score} / $total',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              progress.league.icon,
                                              color: progress.league.color,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                'Ligue ${progress.league.name} · ${progress.points} pts',
                                                style: TextStyle(
                                                  color: progress.league.color,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress.score / total,
                                  minHeight: 10,
                                  semanticsLabel: 'Progression globale',
                                  backgroundColor: const Color(0xFF3A2F6B),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                nextLeague(progress.points) == null
                                    ? 'Sommet du classement atteint !'
                                    : 'Encore ${nextLeague(progress.points)!.minPoints - progress.points} pts '
                                          'pour la ligue ${nextLeague(progress.points)!.name}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      GameCard(
                        accent: progress.dailyDone
                            ? const Color(0xFF4DE1C1)
                            : const Color(0xFFFFC857),
                        leading: Icon(
                          progress.dailyDone
                              ? Icons.check_circle_rounded
                              : Icons.local_fire_department_rounded,
                          color: progress.dailyDone
                              ? const Color(0xFF4DE1C1)
                              : const Color(0xFFFFC857),
                        ),
                        title: Text(
                          'Défi du jour : ${progress.dailyChallenge.title}',
                        ),
                        subtitle: Text(
                          progress.dailyDone
                              ? 'Défi relevé ! +$dailyBonusPoints pts gagnés'
                              : '${progress.dailyWins} / ${progress.dailyChallenge.target} '
                                    'parades réussies · +$dailyBonusPoints pts à gagner',
                        ),
                        trailing: null,
                      ),
                    ],
                  ),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GameCard(
                        accent: const Color(0xFFFF6B8B),
                        leading: const Icon(
                          Icons.favorite_rounded,
                          color: Color(0xFFFF6B8B),
                        ),
                        title: const Text('Mes favoris'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                FavoritesScreen(progress: progress),
                          ),
                        ),
                      ),
                      GameCard(
                        leading: const Icon(Icons.book_outlined),
                        title: const Text('Mes confidences'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) =>
                                PrivateNotesScreen(progress: progress),
                          ),
                        ),
                      ),
                      GameCard(
                        leading: const Icon(Icons.merge_type_rounded),
                        title: const Text('Fusion de parades'),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const ShieldMergeScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Choisir un domaine',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFF4F1FF),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Choisissez un domaine de vie pour découvrir ses thèmes.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 12.0;
                    final largeText =
                        MediaQuery.textScalerOf(context).scale(1) > 1.2;
                    final columns = constraints.maxWidth >= 520 && !largeText
                        ? 2
                        : 1;
                    Widget domainCard(int index) {
                      return GameCard(
                        leading: _IconBadge(
                          icon: domains[index].icon,
                          background: const Color(0xFF3B2D80),
                          color: const Color(0xFFFFC857),
                        ),
                        title: Text(domains[index].title),
                        subtitle: Text(
                          '${domains[index].description}\n'
                          '${domains[index].modules.length} thèmes',
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => DomainScreen(
                              domain: domains[index],
                              progress: progress,
                            ),
                          ),
                        ),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (columns == 1)
                          for (var index = 0; index < domains.length; index++)
                            domainCard(index)
                        else
                          for (
                            var index = 0;
                            index < domains.length;
                            index += 2
                          )
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(child: domainCard(index)),
                                  const SizedBox(width: gap),
                                  Expanded(
                                    child: index + 1 < domains.length
                                        ? domainCard(index + 1)
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({
    required this.icon,
    required this.background,
    required this.color,
  });

  final IconData icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: color),
    );
  }
}
