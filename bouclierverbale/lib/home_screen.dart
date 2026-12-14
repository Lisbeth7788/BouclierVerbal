import 'package:flutter/material.dart';

import 'domain_screen.dart';
import 'favorites_screen.dart';
import 'game_widgets.dart';
import 'information_screen.dart';
import 'league.dart';
import 'private_notes_screen.dart';
import 'progress.dart';
import 'scenarios.dart';
import 'search_screen.dart';
import 'shield_merge_game.dart';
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
                builder: (context) => InformationScreen(
                  onEraseAll: () async {
                    await progress.eraseAll();
                    await LocalShieldMergeStore().write('[]');
                  },
                ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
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
                        Color(0xD01A1040),
                        BlendMode.srcOver,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7B3FE4).withValues(alpha: 0.45),
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0x33FFC857),
                          border: Border.all(
                            color: const Color(0xFFFFC857),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          size: 40,
                          color: Color(0xFFFFC857),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFFFFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'UN PAS À LA FOIS',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: const Color(0xFFFFC857),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Votre voix mérite sa place.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Entraînez-vous à répondre avec calme et assurance. '
                        'Chaque petit pas compte.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFFEDE8FF),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeroPill(
                            icon: Icons.category_rounded,
                            label: '${domains.length} domaines',
                          ),
                          _HeroPill(
                            icon: Icons.bolt_rounded,
                            label: '$total scénarios',
                          ),
                        ],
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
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
                                Flexible(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Votre progression',
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.labelLarge,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Score : ${progress.score} / $total',
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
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
                              textAlign: TextAlign.center,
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final shortcuts = [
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
                        ];
                        final largeText =
                            MediaQuery.textScalerOf(context).scale(1) > 1.2;
                        if (constraints.maxWidth < 700 || largeText) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: shortcuts,
                          );
                        }
                        return IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < shortcuts.length; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                Expanded(child: shortcuts[i]),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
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
                    const gap = 14.0;
                    final largeText =
                        MediaQuery.textScalerOf(context).scale(1) > 1.2;
                    final columns = largeText || constraints.maxWidth < 520
                        ? 1
                        : constraints.maxWidth >= 900
                        ? 3
                        : 2;
                    Widget tile(int index) => _DomainTile(
                      domain: domains[index],
                      color: _domainColors[index % _domainColors.length],
                      done: domains[index].modules.fold(
                        0,
                        (sum, module) => sum + progress.scoreFor(module),
                      ),
                      total: domains[index].modules.fold(
                        0,
                        (sum, module) => sum + module.scenarios.length,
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

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var start = 0;
                          start < domains.length;
                          start += columns
                        )
                          Padding(
                            padding: const EdgeInsets.only(bottom: gap),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var c = 0; c < columns; c++) ...[
                                    if (c > 0) const SizedBox(width: gap),
                                    Expanded(
                                      child: start + c < domains.length
                                          ? tile(start + c)
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ],
                              ),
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

const _domainColors = [
  Color(0xFF7B3FE4),
  Color(0xFF1FB8A0),
  Color(0xFFFF6B8B),
  Color(0xFF3D8BFF),
  Color(0xFFFFA43D),
];

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFFFFC857)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DomainTile extends StatelessWidget {
  const _DomainTile({
    required this.domain,
    required this.color,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final LifeDomain domain;
  final Color color;
  final int done;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GameCard(
      accent: color,
      trailing: null,
      onTap: onTap,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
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
            child: Icon(domain.icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${domain.modules.length} thèmes',
              style: theme.textTheme.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            domain.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 2),
          Text(
            domain.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 6,
              color: color,
              semanticsLabel: 'Avancement du domaine ${domain.title}',
              backgroundColor: const Color(0xFF3A2F6B),
            ),
          ),
          const SizedBox(height: 4),
          Text('$done / $total réussis', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
