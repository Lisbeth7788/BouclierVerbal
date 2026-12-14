import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class InformationScreen extends StatelessWidget {
  const InformationScreen({super.key, this.onEraseAll});

  final Future<void> Function()? onEraseAll;

  Future<void> _confirmErase(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tout effacer ?'),
        content: const Text(
          'Votre score, vos favoris, vos confidences et vos boucliers '
          'fusionnés seront supprimés de cet appareil. Cette action est '
          'définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Tout effacer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await onEraseAll!();
      messenger.showSnackBar(
        const SnackBar(content: Text('Toutes vos données ont été effacées.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Impossible d’effacer les données.')),
      );
    }
  }

  Future<void> _openLink(BuildContext context, String address) async {
    try {
      final opened = await launchUrl(Uri.parse(address));
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir le lien.')),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d’ouvrir le lien.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Aide et informations')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Votre sécurité d’abord',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Les scénarios sont des exercices, pas des conseils adaptés '
                'à chaque situation. Vous n’êtes jamais obligé de répondre : '
                'éloignez-vous si possible et demandez de l’aide si vous '
                'vous sentez en danger.',
              ),
              const SizedBox(height: 12),
              const Text(
                'En France, en cas de danger immédiat : appelez le 17 ou '
                'le 112. Si vous ne pouvez pas parler, envoyez un SMS au 114. '
                'Le 112 fonctionne aussi dans l’Union européenne. Ailleurs, '
                'contactez les secours de votre pays.',
              ),
              const SizedBox(height: 12),
              const Text(
                'En France, le 3919 est un numéro gratuit d’écoute, '
                'd’information et d’orientation pour les femmes victimes '
                'de violences. Ce n’est pas un numéro d’urgence.',
              ),
              TextButton.icon(
                onPressed: () => _openLink(
                  context,
                  'https://www.service-public.gouv.fr/particuliers/vosdroits/F12544',
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Violences conjugales : Service public'),
              ),
              const Text(
                'En France, pour une situation de discrimination, le Défenseur '
                'des droits propose une écoute et un accompagnement au 3928 '
                '(prix d’un appel local) et sur son site.',
              ),
              TextButton.icon(
                onPressed: () =>
                    _openLink(context, 'https://www.antidiscriminations.fr/'),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Contacter Antidiscriminations.fr'),
              ),
              const SizedBox(height: 12),
              Text(
                'Données et confidentialité',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'L’application enregistre votre score, vos favoris et, si '
                'vous le choisissez, vos confidences sur '
                'votre appareil ou dans votre navigateur. Elle ne synchronise '
                'pas ces données entre appareils et ne les envoie pas à un '
                'compte utilisateur. La recherche reste dans l’application.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Les confidences, leurs sujets et leurs dates ne sont pas '
                'transmis à l’administrateur '
                'par l’application et ne sont pas chiffrés. Une personne '
                'ayant accès à l’appareil ou au navigateur peut les lire. '
                'Les sauvegardes de votre appareil peuvent aussi les inclure. '
                'Vous pouvez les modifier ou les supprimer dans Mes confidences.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Sur le Web, ces données dépendent de l’adresse et du port. '
                'Effacer les données du site ou de l’application peut supprimer '
                'votre progression et vos confidences. '
                'Les liens externes et l’hébergeur peuvent traiter des données '
                'de connexion selon leurs propres pratiques.',
              ),
              if (onEraseAll != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmErase(context),
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: const Text('Tout effacer'),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                'Conditions d’utilisation',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Bouclier Verbal est un outil d’entraînement et d’information. '
                'Les réponses proposées sont des exemples à adapter ; elles '
                'ne remplacent pas une aide professionnelle, juridique ou '
                'd’urgence. Chacun peut choisir de ne pas répondre.',
              ),
              const SizedBox(height: 20),
              Text(
                'Mentions légales',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Projet personnel destiné à la France. Contact : '
                'ducteillisbeth@gmail.com.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Informations à compléter avant toute publication : identité '
                'et coordonnées de l’éditeur selon le cadre applicable, '
                'ainsi que l’identité et les coordonnées complètes de '
                'l’hébergeur. Hostinger est envisagé mais l’hébergement '
                'effectif et ses coordonnées restent à confirmer.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Ces informations et conditions sont provisoires et doivent '
                'être vérifiées avant publication, notamment selon le mode '
                'd’hébergement et les services tiers réellement utilisés.',
              ),
              TextButton.icon(
                onPressed: () => _openLink(
                  context,
                  'https://www.cnil.fr/fr/cookies-et-autres-traceurs/que-dit-la-loi',
                ),
                icon: const Icon(Icons.open_in_new),
                label: const Text('En savoir plus sur les traceurs (CNIL)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
