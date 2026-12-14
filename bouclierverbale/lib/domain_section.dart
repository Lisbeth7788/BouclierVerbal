import 'package:flutter/material.dart';

import 'game_widgets.dart';

class GradientBadge extends StatelessWidget {
  const GradientBadge({super.key, required this.icon, required this.color});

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

// Carte de domaine : seul le titre est visible, le contenu apparaît au clic.
class DomainSectionCard extends StatefulWidget {
  const DomainSectionCard({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.countLabel,
    required this.children,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String countLabel;
  final List<Widget> children;

  @override
  State<DomainSectionCard> createState() => _DomainSectionCardState();
}

class _DomainSectionCardState extends State<DomainSectionCard> {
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
          GradientBadge(icon: widget.icon, color: widget.color),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.countLabel,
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
      subtitle: _open ? Column(children: widget.children) : null,
    );
  }
}

// Grille flexible : 1, 2 ou 3 colonnes selon la largeur et la taille du texte.
class DomainSectionGrid extends StatelessWidget {
  const DomainSectionGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final columns = MediaQuery.textScalerOf(context).scale(1) > 1.2
            ? 1
            : constraints.maxWidth >= 1000
            ? 3
            : constraints.maxWidth >= 640
            ? 2
            : 1;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          alignment: WrapAlignment.center,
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
