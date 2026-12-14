import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_lock.dart';
import 'progress.dart';

class _PinDialog extends StatefulWidget {
  const _PinDialog();

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!AppLockController.isValidPin(_pin.text)) {
      setState(() => _error = 'Le code doit contenir de 4 à 8 chiffres.');
    } else if (_pin.text != _confirm.text) {
      setState(() => _error = 'Les deux codes sont différents.');
    } else {
      Navigator.of(context).pop(_pin.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Choisir un code'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pin,
            autofocus: true,
            obscureText: true,
            maxLength: 8,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Code (4 à 8 chiffres)',
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirm,
            obscureText: true,
            maxLength: 8,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Confirmer le code',
              counterText: '',
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Enregistrer')),
      ],
    );
  }
}

class InformationScreen extends StatelessWidget {
  const InformationScreen({super.key, this.onEraseAll, this.progress});

  final Future<void> Function()? onEraseAll;
  final ProgressController? progress;

  Future<void> _copyBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: progress!.exportData()));
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Sauvegarde copiée. Elle contient vos confidences : '
          'gardez-la dans un endroit privé.',
        ),
      ),
    );
  }

  Future<void> _restoreBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurer une sauvegarde'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 6,
          decoration: const InputDecoration(
            labelText: 'Collez votre sauvegarde',
            helperText: 'Vos données actuelles seront remplacées.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Restaurer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    try {
      await progress!.importData(value.trim());
      messenger.showSnackBar(
        const SnackBar(content: Text('Sauvegarde restaurée.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Sauvegarde invalide : rien n’a changé.')),
      );
    }
  }

  Future<void> _setPin(BuildContext context, AppLockController lock) async {
    final messenger = ScaffoldMessenger.of(context);
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => const _PinDialog(),
    );
    if (pin == null) return;
    try {
      await lock.setPin(pin);
      messenger.showSnackBar(
        const SnackBar(content: Text('Verrouillage par code activé.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Impossible d’enregistrer le code.')),
      );
    }
  }

  Future<void> _removePin(BuildContext context, AppLockController lock) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await lock.removePin();
      messenger.showSnackBar(
        const SnackBar(content: Text('Verrouillage par code désactivé.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Impossible de désactiver le code.')),
      );
    }
  }

  Future<void> _confirmErase(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final lock = AppLockScope.maybeOf(context);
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
      await lock?.removePin();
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
                'Cette application ne remplace ni un professionnel de santé, '
                'ni un avocat, ni les services d’urgence.',
                style: TextStyle(fontWeight: FontWeight.w700),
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
                'En France, si vous traversez une détresse psychologique ou '
                'avez des pensées suicidaires, le 3114 est un numéro gratuit, '
                'accessible à toute heure. Pour un enfant en danger, appelez '
                'le 119.',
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
              const SizedBox(height: 8),
              if (progress != null) ...[
                const Text(
                  'Changer d’appareil : copiez votre sauvegarde, puis collez-la '
                  'sur le nouvel appareil.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _copyBackup(context),
                      icon: const Icon(Icons.copy_all_outlined),
                      label: const Text('Copier ma sauvegarde'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _restoreBackup(context),
                      icon: const Icon(Icons.restore),
                      label: const Text('Restaurer une sauvegarde'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (AppLockScope.maybeOf(context) case final lock?) ...[
                const Text(
                  'Verrouillage par code : demande un code de 4 à 8 chiffres '
                  'à l’ouverture et au retour dans l’application. Il décourage '
                  'un accès occasionnel, mais ne chiffre pas les données.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _setPin(context, lock),
                      icon: const Icon(Icons.lock_outline),
                      label: Text(
                        lock.enabled ? 'Changer le code' : 'Activer le code',
                      ),
                    ),
                    if (lock.enabled)
                      OutlinedButton.icon(
                        onPressed: () => _removePin(context, lock),
                        icon: const Icon(Icons.lock_open),
                        label: const Text('Désactiver le code'),
                      ),
                  ],
                ),
              ],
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
                'Projet personnel destiné à la France. Pour toute question sur '
                'l’application, utilisez les échanges du dépôt public du projet '
                'sur GitHub.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Éditeur : personne physique non professionnelle, qui a choisi '
                'de rester anonyme (article 6, III, 2 de la loi pour la '
                'confiance dans l’économie numérique). Son identité est '
                'communiquée à l’hébergeur.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Hébergeur : Hostinger International Ltd, 61 Lordou Vironos '
                'Street, 6023 Larnaca, Chypre. Site : www.hostinger.fr.',
              ),
              const SizedBox(height: 8),
              const Text(
                'Ces informations et conditions peuvent évoluer selon le mode '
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
