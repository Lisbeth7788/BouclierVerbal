import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  static const _green = Color(0xFF4DE1C1);
  static const _red = Color(0xFFFF6B8B);

  final ScrollController _scrollController = ScrollController();
  late int scenarioIndex;
  int? selectedIndex;
  bool validated = false;
  bool timedOut = false;
  bool? lastSuccess;
  bool started = false;
  int? _secondsLeft;
  Timer? _timer;

  bool get _hasDuel => widget.progress.duelSeconds != null;

  @override
  void initState() {
    super.initState();
    scenarioIndex = widget.initialScenarioIndex;
    started = !_hasDuel;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // Le chronomètre ne démarre que lorsque le joueur appuie sur « Lancer le duel ».
  void _startDuel() {
    setState(() => started = true);
    _startTimer();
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
    _timer?.cancel();
    setState(() {
      scenarioIndex = index;
      selectedIndex = null;
      validated = false;
      timedOut = false;
      lastSuccess = null;
      started = !_hasDuel;
      _secondsLeft = null;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  void _openNote(String noteId, String subject) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => PrivateNoteEditor(
          progress: widget.progress,
          noteId: noteId,
          subject: subject,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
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
                _header(context),
                const SizedBox(height: 16),
                DuelHud(
                  shield: widget.progress.shield,
                  secondsLeft: validated || !started ? null : _secondsLeft,
                  totalSeconds: widget.progress.duelSeconds,
                  lastSuccess: lastSuccess,
                ),
                const SizedBox(height: 20),
                if (started) ..._arena(context) else _readyCard(context),
                const SizedBox(height: 32),
                _phrases(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final theme = Theme.of(context);
    final module = widget.module;
    final busy = widget.progress.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              'Scénario ${scenarioIndex + 1} sur ${module.scenarios.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              'Scénarios réussis : ${widget.progress.scoreFor(module)} / ${module.scenarios.length}',
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(
              width: 200,
              child: DropdownButton<int>(
                value: scenarioIndex,
                isExpanded: true,
                hint: const Text('Accéder à un scénario'),
                items: [
                  for (var index = 0; index < module.scenarios.length; index++)
                    DropdownMenuItem(
                      value: index,
                      child: Text(
                        'Scénario ${index + 1}'
                        '${widget.progress.isCompleted(module.scenarios[index].id) ? ' · réussi' : ''}',
                      ),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (index) {
                        if (index != null && index != scenarioIndex) {
                          showScenario(index);
                        }
                      },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: widget.progress.scoreFor(module) / module.scenarios.length,
            semanticsLabel: 'Scénarios réussis',
            minHeight: 8,
            backgroundColor: const Color(0xFF3A2F6B),
          ),
        ),
      ],
    );
  }

  Widget _readyCard(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B2D80), Color(0xFF241C52)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFF5B49C9), width: 2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.shield_moon_rounded, size: 56, color: _green),
          const SizedBox(height: 12),
          Text(
            'Prêt pour le duel ?',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Vous aurez ${widget.progress.duelSeconds} secondes pour choisir la '
            'parade la plus tempérée. Le chrono démarre quand vous appuyez.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: widget.progress.busy ? null : _startDuel,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Lancer le duel'),
          ),
        ],
      ),
    );
  }

  List<Widget> _arena(BuildContext context) {
    final theme = Theme.of(context);
    final module = widget.module;
    final scenario = module.scenarios[scenarioIndex];
    final isLast = scenarioIndex + 1 == module.scenarios.length;
    final busy = widget.progress.busy;
    return [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2158),
          border: Border.all(color: const Color(0xFF5B49C9), width: 2),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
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
      const SizedBox(height: 20),
      Text(
        'Choisissez votre parade',
        textAlign: TextAlign.center,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 12),
      _grid([
        for (var index = 0; index < scenario.options.length; index++)
          _optionTile(context, scenario, index),
      ], minWidth: 320),
      const SizedBox(height: 16),
      if (!validated)
        Align(
          child: FilledButton.icon(
            onPressed: selectedIndex == null || busy ? null : validate,
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('Valider ma réponse'),
          ),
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
            side: const BorderSide(color: _green, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  !timedOut && scenario.options[selectedIndex!].isTempered
                      ? 'Réponse tempérée'
                      : timedOut
                      ? 'Temps écoulé : la réponse la plus tempérée'
                      : 'Une réponse plus tempérée',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: _green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(scenario.temperedOption.text, textAlign: TextAlign.center),
                FavoriteButton(
                  progress: widget.progress,
                  id: scenarioFavoriteId(scenario),
                ),
                const SizedBox(height: 8),
                Text(scenario.explanation, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () => _openNote(
                      'scenario:${scenario.id}',
                      scenario.situation,
                    ),
              icon: const Icon(Icons.edit_note),
              label: const Text('Écrire une confidence (facultatif)'),
            ),
            if (isLast)
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () => _openNote(
                        'theme:${module.id}',
                        'Bilan du thème : ${module.title}',
                      ),
                icon: const Icon(Icons.book_outlined),
                label: const Text('Écrire un bilan du thème (facultatif)'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          child: FilledButton.icon(
            onPressed: busy
                ? null
                : isLast
                ? () => widget.embedded
                      ? showScenario(0)
                      : Navigator.of(context).pop()
                : () => showScenario(scenarioIndex + 1),
            icon: Icon(
              isLast ? Icons.replay_rounded : Icons.arrow_forward_rounded,
            ),
            label: Text(
              !isLast
                  ? 'Scénario suivant'
                  : widget.embedded
                  ? 'Recommencer ce thème'
                  : 'Retour aux modules',
            ),
          ),
        ),
      ],
    ];
  }

  Widget _optionTile(BuildContext context, Scenario scenario, int index) {
    final option = scenario.options[index];
    final selected = selectedIndex == index;
    final enabled = !validated && !widget.progress.busy;
    Color border = selected
        ? Theme.of(context).colorScheme.primary
        : const Color(0xFF5B49C9);
    Color fill = selected ? const Color(0xFF3B2D80) : const Color(0xFF241C52);
    if (validated) {
      if (option.isTempered) {
        border = _green;
        fill = const Color(0xFF1B4B4A);
      } else if (selected) {
        border = _red;
        fill = const Color(0xFF4A2147);
      }
    }
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border, width: 2),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          onTap: enabled ? () => setState(() => selectedIndex = index) : null,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: border,
                  foregroundColor: const Color(0xFF14102E),
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(option.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phrases(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Phrases prêtes à l’emploi',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'À adapter à la situation et à vos besoins.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        _grid([
          for (final phrase in widget.module.phrases)
            GameCard(
              accent: _green,
              leading: const Icon(Icons.format_quote_rounded, color: _green),
              title: Text(phrase.text),
              trailing: FavoriteButton(
                progress: widget.progress,
                id: phraseFavoriteId(phrase),
              ),
            ),
        ], minWidth: 340),
        const SizedBox(height: 8),
        Text(
          'Si l’échange devient menaçant, votre sécurité passe avant '
          'la réponse : éloignez-vous et sollicitez une aide adaptée.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  // Répartit les éléments sur autant de colonnes que la largeur le permet.
  Widget _grid(List<Widget> children, {required double minWidth}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = ((constraints.maxWidth + gap) / (minWidth + gap))
            .floor()
            .clamp(1, children.isEmpty ? 1 : children.length);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
