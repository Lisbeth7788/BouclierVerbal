import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'game_widgets.dart';

class DuelHud extends StatelessWidget {
  const DuelHud({
    super.key,
    required this.shield,
    required this.secondsLeft,
    required this.totalSeconds,
    this.lastSuccess,
  });

  final int shield;
  final int? secondsLeft;
  final int? totalSeconds;
  final bool? lastSuccess;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shieldColor = shield > 50
        ? const Color(0xFF4DE1C1)
        : shield > 25
        ? const Color(0xFFFFC857)
        : const Color(0xFFFF6B8B);
    final left = secondsLeft;
    final total = totalSeconds;
    final urgent = left != null && total != null && left <= total ~/ 4;
    final playerMood = lastSuccess == true
        ? AvatarMood.happy
        : lastSuccess == false || shield == 0
        ? AvatarMood.sad
        : urgent || shield <= 25
        ? AvatarMood.worried
        : AvatarMood.calm;
    final criticMood = lastSuccess == true
        ? AvatarMood.sad
        : lastSuccess == false
        ? AvatarMood.happy
        : AvatarMood.calm;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1542),
        border: Border.all(color: shieldColor, width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GameAvatar(mood: playerMood, size: 48),
                ),
              ),
              const Text(
                'VS',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFFC857),
                  letterSpacing: 2,
                ),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: GameAvatar(
                    mood: criticMood,
                    name: 'Le critique',
                    size: 48,
                    color: const Color(0xFFFF6B8B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.shield_rounded, color: shieldColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  shield == 0
                      ? 'Bouclier brisé : il se recharge à chaque bonne réponse'
                      : 'Bouclier : $shield %',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: shield / 100),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 14,
                color: shieldColor,
                backgroundColor: const Color(0xFF3A2F6B),
                semanticsLabel: 'Jauge de bouclier',
              ),
            ),
          ),
          if (left != null && total != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.timer_rounded,
                  color: urgent ? const Color(0xFFFF6B8B) : Colors.white70,
                ),
                const SizedBox(width: 8),
                Text(
                  'Temps restant : $left s',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: urgent ? const Color(0xFFFF6B8B) : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: left / total,
                minHeight: 8,
                color: urgent ? const Color(0xFFFF6B8B) : Colors.white70,
                backgroundColor: const Color(0xFF3A2F6B),
                semanticsLabel: 'Temps restant',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DuelResultBanner extends StatelessWidget {
  const DuelResultBanner({
    super.key,
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;

  @override
  Widget build(BuildContext context) {
    final color = success ? const Color(0xFF4DE1C1) : const Color(0xFFFF6B8B);
    return Semantics(
      liveRegion: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        builder: (context, t, child) {
          final scale = success ? Curves.elasticOut.transform(t) : 1.0;
          final shake = success
              ? 0.0
              : math.sin(t * math.pi * 6) * (1 - t) * 12;
          return Transform.translate(
            offset: Offset(shake, 0),
            child: Transform.scale(
              scale: scale.clamp(0.0, 1.3),
              child: Stack(
                alignment: Alignment.center,
                children: [if (success) ..._sparkles(t, color), child!],
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            border: Border.all(color: color, width: 2),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                success ? Icons.verified_rounded : Icons.heart_broken_rounded,
                color: color,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  message,
                  style: TextStyle(color: color, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _sparkles(double t, Color color) => [
    for (var i = 0; i < 8; i++)
      Positioned(
        left: 0,
        right: 0,
        child: Transform.translate(
          offset: Offset(
            math.cos(i * math.pi / 4) * 90 * t,
            math.sin(i * math.pi / 4) * 40 * t,
          ),
          child: Opacity(
            opacity: (1 - t).clamp(0.0, 1.0),
            child: Icon(Icons.star_rounded, color: color, size: 18),
          ),
        ),
      ),
  ];
}
