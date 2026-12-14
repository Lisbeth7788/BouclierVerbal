import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const domainColors = [
  Color(0xFF7B3FE4),
  Color(0xFF1FB8A0),
  Color(0xFFFF6B8B),
  Color(0xFF3D8BFF),
  Color(0xFFFFA43D),
];

enum AvatarMood { calm, happy, sad, worried }

extension on AvatarMood {
  String get face => switch (this) {
    AvatarMood.calm => '🙂',
    AvatarMood.happy => '😎',
    AvatarMood.sad => '😵',
    AvatarMood.worried => '😰',
  };

  String get label => switch (this) {
    AvatarMood.calm => 'serein',
    AvatarMood.happy => 'ravi',
    AvatarMood.sad => 'touché',
    AvatarMood.worried => 'sous pression',
  };
}

/// Avatar rond dont l'expression change avec une petite animation.
class GameAvatar extends StatelessWidget {
  const GameAvatar({
    super.key,
    required this.mood,
    this.name = 'Vous',
    this.size = 56,
    this.color = const Color(0xFFFFC857),
  });

  final AvatarMood mood;
  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$name : ${mood.label}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2A2158),
              border: Border.all(color: color, width: 3),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 12),
              ],
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.elasticOut,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: RotationTransition(
                  turns: Tween(begin: -0.08, end: 0.0).animate(animation),
                  child: child,
                ),
              ),
              child: Text(
                mood.face,
                key: ValueKey(mood),
                style: TextStyle(fontSize: size * 0.5),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Carte interactive qui remplace les lignes de liste : effet d'appui,
/// retour haptique et sémantique de bouton.
class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing = const Icon(Icons.arrow_forward_rounded),
    this.accent = const Color(0xFF5B49C9),
    this.onTap,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Color accent;
  final VoidCallback? onTap;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final highlighted = enabled && (_hovered || _pressed);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : (_hovered ? 1.015 : 1),
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: const Color(0xFF1F1948),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: highlighted ? const Color(0xFFFFC857) : widget.accent,
              width: 2,
            ),
            boxShadow: highlighted
                ? [
                    BoxShadow(
                      color: const Color(0xFFFFC857).withValues(alpha: 0.3),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      SystemSound.play(SystemSoundType.click);
                      widget.onTap!();
                    }
                  : null,
              onHover: (value) => setState(() => _hovered = value),
              onHighlightChanged: _setPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.leading != null) ...[
                      widget.leading!,
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          DefaultTextStyle.merge(
                            style: const TextStyle(fontWeight: FontWeight.w800),
                            textAlign: TextAlign.center,
                            child: widget.title,
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 4),
                            DefaultTextStyle.merge(
                              textAlign: TextAlign.center,
                              child: widget.subtitle!,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (widget.trailing != null) ...[
                      const SizedBox(width: 10),
                      widget.trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
