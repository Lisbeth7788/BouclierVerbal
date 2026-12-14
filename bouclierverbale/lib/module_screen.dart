import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'adaptive_columns.dart';
import 'duel_hud.dart';
import 'favorite_button.dart';
import 'game_widgets.dart';
import 'information_screen.dart';
import 'private_notes_screen.dart';
import 'progress.dart';
import 'scenarios.dart';

class ModuleScreen extends StatefulWidget {
  const ModuleScreen({
    super.key,
    required this.module,
    required this.progress,
    this.initialScenarioIndex = 0,
    this.embedded = false,
  }) : assert(initialScenarioIndex >= 0);

  final TrainingModule module;
  final ProgressController progress;
  final int initialScenarioIndex;
  final bool embedded;

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  final ScrollController _scrollController = ScrollController();
  late int scenarioIndex;
  int? selectedIndex;
  bool validated = false;
  bool timedOut = false;
  bool? lastSuccess;
  int? _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    scenarioIndex = widget.initialScenarioIndex;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    final seconds = widget.progress.duelSeconds;
    if (seconds == null) return;
    _secondsLeft = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || validated) return;
      setState(() => _secondsLeft = _secondsLeft! - 1);
      if (_secondsLeft! <= 0 && !widget.progress.busy) _timeUp();
    });
  }

  void _timeUp() {
    _timer?.cancel();
    widget.progress.applyDuelResult(false);
    _feedback(false);
    setState(() {
      validated = true;
      timedOut = true;
      lastSuccess = false;
      _secondsLeft = 0;
    });
  }

  // Les sons système ne sont pas disponibles sur toutes les plateformes.
  void _feedback(bool success) {
    SystemSound.play(success ? SystemSoundType.click : SystemSoundType.alert);
    if (success) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> validate() async {
    final scenario = widget.module.scenarios[scenarioIndex];
    if (selectedIndex == null || widget.progress.busy || validated) return;
    final success = scenario.options[selectedIndex!].isTempered;
    if (success) {
      try {
        await widget.progress.complete(scenario.id);
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible d’enregistrer le score. Réessayez.'),
          ),
        );
        return;
      }
    }
    if (!mounted || validated) return;
    _timer?.cancel();
    widget.progress.applyDuelResult(success);
    _feedback(success);
    setState(() {
      validated = true;
      lastSuccess = success;
    });
  }

  void showScenario(int index) {
    setState(() {
      scenarioIndex = index;
      selectedIndex = null;
      validated = false;
      timedOut = false;
      lastSuccess = null;
    });
    _startTimer();
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final module = widget.module;
    final scenario = module.scenarios[scenarioIndex];
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(module.title),
              actions: [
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
          constraints: const BoxConstraints(maxWidth: 1100),
          child: AnimatedBuilder(
            animation: widget.progress,
            builder: (context, child) => ListView(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              children: [
                AdaptiveColumns(
                  breakpoint: 560,
                  leadingFlex: 3,
                  trailingFlex: 2,
                  leading: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Scénario ${scenarioIndex + 1} sur ${module.scenarios.length}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Scénarios réussis : ${widget.progress.scoreFor(module)} / ${module.scenarios.length}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      DuelHud(
                        shield: widget.progress.shield,
                        secondsLeft: validated ? null : _secondsLeft,
                        totalSeconds: widget.progress.duelSeconds,
                        lastSuccess: lastSuccess,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Accéder directement à un scénario',
                        style: theme.textTheme.labelLarge,
                      ),
                      DropdownButton<int>(
                        value: scenarioIndex,
                        isExpanded: true,
                        items: [
                          for (
                            var index = 0;
                            index < module.scenarios.length;
                            index++
                          )
                            DropdownMenuItem(
                              value: index,
                              child: Text(
                                'Scénario ${index + 1}'
                                '${widget.progress.isCompleted(module.scenarios[index].id) ? ' · réussi' : ''}',
                              ),
                            ),
                        ],
                        onChanged: widget.progress.busy
                            ? null
                            : (index) {
                                if (index != null && index != scenarioIndex) {
                                  showScenario(index);
                                }
                              },
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value:
                              widget.progress.scoreFor(module) /
                              module.scenarios.length,
                          semanticsLabel: 'Scénarios réussis',
                          minHeight: 8,
                          backgroundColor: const Color(0xFF3A2F6B),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2158),
                          border: Border.all(
                            color: const Color(0xFF5B49C9),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'LA SITUATION',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              scenario.situation,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: const Color(0xFFF4F1FF),
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Quelle réponse vous semble la plus tempérée ?',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Un duel est lancé : choisissez et validez avant la fin du '
                        'temps. Une bonne réponse recharge le bouclier, une '
                        'mauvaise ou un temps écoulé le fait baisser.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      RadioGroup<int>(
                        groupValue: selectedIndex,
                        onChanged: (value) =>
                            setState(() => selectedIndex = value),
                        child: Column(
                          children: [
                            for (
                              var index = 0;
                              index < scenario.options.length;
                              index++
                            )
                              Card(
                                color: selectedIndex == index
                                    ? const Color(0xFF3B2D80)
                                    : const Color(0xFF241C52),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: BorderSide(
                                    color: selectedIndex == index
                                        ? theme.colorScheme.primary
                                        : const Color(0xFF5B49C9),
                                    width: 2,
                                  ),
                                ),
                                child: RadioListTile<int>(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  title: Text(
                                    scenario.options[index].text,
                                    textAlign: TextAlign.center,
                                  ),
                                  value: index,
                                  enabled: !validated && !widget.progress.busy,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!validated)
                        FilledButton(
                          onPressed:
                              selectedIndex == null || widget.progress.busy
                              ? null
                              : validate,
                          child: const Text('Valider ma réponse'),
                        )
                      else ...[
                        if (lastSuccess != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DuelResultBanner(
                              key: ValueKey('$scenarioIndex-$lastSuccess'),
                              success: lastSuccess!,
                              message: lastSuccess!
                                  ? 'Parade réussie ! Bouclier +${ProgressController.shieldGain} %'
                                  : timedOut
                                  ? 'Temps écoulé ! Bouclier −${ProgressController.shieldLoss} %'
                                  : 'Parade ratée ! Bouclier −${ProgressController.shieldLoss} %',
                            ),
                          ),
                        Card(
                          color: const Color(0xFF2A2158),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(
                              color: Color(0xFF4DE1C1),
                              width: 2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Center(
                                  child: Text(
                                    !timedOut &&
                                            scenario
                                                .options[selectedIndex!]
                                                .isTempered
                                        ? 'Réponse tempérée'
                                        : timedOut
                                        ? 'Temps écoulé : la réponse la plus tempérée'
                                        : 'Une réponse plus tempérée',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: const Color(0xFF4DE1C1),
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  scenario.temperedOption.text,
                                  textAlign: TextAlign.center,
                                ),
                                Align(
                                  alignment: Alignment.center,
                                  child: FavoriteButton(
                                    progress: widget.progress,
                                    id: scenarioFavoriteId(scenario),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  scenario.explanation,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: widget.progress.busy
                              ? null
                              : () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (context) => PrivateNoteEditor(
                                      progress: widget.progress,
                                      noteId: 'scenario:${scenario.id}',
                                      subject: scenario.situation,
                                    ),
                                  ),
                                ),
                          icon: const Icon(Icons.edit_note),
                          label: const Text(
                            'Écrire une confidence (facultatif)',
                          ),
                        ),
                        if (scenarioIndex + 1 == module.scenarios.length)
                          OutlinedButton.icon(
                            onPressed: widget.progress.busy
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (context) => PrivateNoteEditor(
                                        progress: widget.progress,
                                        noteId: 'theme:${module.id}',
                                        subject:
                                            'Bilan du thème : ${module.title}',
                                      ),
                                    ),
                                  ),
                            icon: const Icon(Icons.book_outlined),
                            label: const Text(
                              'Écrire un bilan du thème (facultatif)',
                            ),
                          ),
                        const SizedBox(height: 12),
                        if (scenarioIndex + 1 < module.scenarios.length)
                          FilledButton(
                            onPressed: widget.progress.busy
                                ? null
                                : () => showScenario(scenarioIndex + 1),
                            child: const Text('Scénario suivant'),
                          )
                        else
                          FilledButton(
                            onPressed: widget.progress.busy
                                ? null
                                : widget.embedded
                                ? () => showScenario(0)
                                : () => Navigator.of(context).pop(),
                            child: Text(
                              widget.embedded
                                  ? 'Recommencer ce thème'
                                  : 'Retour aux modules',
                            ),
                          ),
                      ],
                    ],
                  ),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Phrases prêtes à l’emploi',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'À adapter à la situation et à vos besoins.',
                        style: theme.textTheme.bodyMedium,
                      ),
                      for (final phrase in module.phrases)
                        GameCard(
                          accent: const Color(0xFF4DE1C1),
                          leading: const Icon(
                            Icons.format_quote_rounded,
                            color: Color(0xFF4DE1C1),
                          ),
                          title: Text(phrase.text),
                          trailing: FavoriteButton(
                            progress: widget.progress,
                            id: phraseFavoriteId(phrase),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'Si l’échange devient menaçant, votre sécurité passe avant '
                        'la réponse : éloignez-vous et sollicitez une aide adaptée.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
