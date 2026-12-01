import 'package:flutter/material.dart';

import 'progress.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.progress, required this.id});

  final ProgressController progress;
  final String id;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) {
        final favorite = progress.isFavorite(id);
        return IconButton(
          tooltip: favorite ? 'Retirer des favoris' : 'Ajouter aux favoris',
          icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
          onPressed: progress.busy
              ? null
              : () async {
                  try {
                    await progress.toggleFavorite(id);
                  } catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Impossible d’enregistrer le favori. Réessayez.',
                        ),
                      ),
                    );
                  }
                },
        );
      },
    );
  }
}
