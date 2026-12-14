# Bouclier Verbal

Application Flutter d'entraînement à répondre avec calme aux critiques
sociales. Le menu donne accès à dix domaines de vie : professionnel,
personnel, social, numérique, relations de couple, famille, proches,
voisinage, inconnus et discriminations. Chaque domaine propose plusieurs
thèmes, chacun avec dix scénarios à trois choix et des phrases à
adapter. Après validation, l'application indique la réponse la plus tempérée
et explique pourquoi elle est proposée.
Pour passer au scénario suivant, choisissez une réponse, sélectionnez
« Valider ma réponse », puis « Scénario suivant » sous l'explication.
Le sélecteur « Accéder directement à un scénario » permet aussi de choisir
n'importe quel scénario sans avoir à parcourir ou réussir les précédents.
La recherche porte sur les domaines, les thèmes et les situations, sans tenir
compte de la casse ni des accents.

L'image de l'accueil est une [photo d'ArtHouse Studio sur Pexels](https://www.pexels.com/photo/aerial-view-of-body-of-water-4628206/),
utilisée selon la [licence Pexels](https://www.pexels.com/license/). Elle est
intégrée à l'application et ne nécessite pas de connexion à Pexels.

Chaque scénario réussi rapporte un point au maximum, même après plusieurs
essais. Les réponses tempérées et les phrases prêtes à l'emploi peuvent être
ajoutées ou retirées des favoris. Le score et les favoris sont conservés
localement sur l'appareil ou dans le navigateur, sans synchronisation entre
appareils. Effacer les données de l'application ou du navigateur les supprime.
Les favoris et les confidences sont regroupés par domaine et par thème.
Dans « Mes favoris », ouvrez un domaine puis un thème pour retrouver les
réponses et phrases enregistrées ; les sections restent visibles même si elles
ne contiennent pas encore de favoris.
Dans « Mes confidences », chaque thème permet d'ajouter plusieurs confidences
avec un sujet et une date de création. La date de modification apparaît après
une modification. Les anciennes confidences restent accessibles : leur date
est indiquée comme inconnue si elle n'a pas été enregistrée.
Après chaque réponse validée, un espace facultatif permet d'écrire une
confidence ; après le dernier scénario, un bilan du thème est aussi proposé.
L'accueil « Mes confidences » permet de les retrouver, modifier et supprimer.
Elles restent stockées localement avec la progression et ne sont pas envoyées
par l'application. Elles ne sont pas chiffrées : une personne ayant accès à
l'appareil ou au navigateur peut les lire, et les sauvegardes de l'appareil
peuvent les inclure. Effacer les données locales peut les supprimer.
Les sujets des nouvelles confidences sont visibles dans leur liste.
La page « Aide et informations » présente des ressources françaises
officielles et décrit les données locales. Les mentions légales et conditions
sont provisoires : compléter les informations de l'éditeur et de l'hébergeur,
puis les faire vérifier avant publication. Vérifier également les traitements
de l'hébergeur et tout service tiers ou traceur effectivement ajouté.

## Publication du code

Le dépôt GitHub est public. Les consignes pour publier les modifications à la
fin d'une demande figurent dans [AGENTS.md](../AGENTS.md) ; elles s'appliquent
aux agents qui les prennent en charge et ne constituent pas une synchronisation
permanente. Ne jamais publier de secrets ni de confidences.

Le code est publié sous [licence MIT](../LICENSE). Le verrouillage par code
(Aide et informations) demande un code à l'ouverture et au retour dans
l'application ; il décourage un accès occasionnel mais ne chiffre pas les
données. « Tout effacer » supprime aussi les données et le code.

## Lancer et vérifier

```sh
flutter run -d web-server --web-port 8767
flutter test
flutter analyze
```

Ouvrir ensuite `http://localhost:8767/`. Dans VS Code, la configuration
« Bouclier Verbal - Chrome (port 8767) » utilise la même adresse. Un seul
serveur peut occuper ce port à la fois : arrêtez le lancement précédent avant
d'en démarrer un autre. Les données locales du navigateur sont associées à
l'adresse et au port ; celles enregistrées sur un autre port ne sont pas
transférées automatiquement.

## Mise en ligne (Hostinger)

### Automatique (recommandé)

À chaque push sur `main` qui touche `bouclierverbale/`, le workflow
`.github/workflows/deploy.yml` analyse, teste, construit le site et l'envoie
par FTPS. Dans GitHub, ouvrez Settings > Secrets and variables > Actions et
créez ces secrets (jamais dans le code) :

- `FTP_SERVER` : hôte FTP indiqué dans hPanel (Fichiers > Comptes FTP) ;
- `FTP_USERNAME` et `FTP_PASSWORD` : identifiants du compte FTP ;
- `FTP_SERVER_DIR` (facultatif) : dossier cible, par exemple `public_html/` ;
  par défaut, la racine du compte FTP.

Sans `FTP_SERVER`, le workflow construit et teste mais n'envoie rien. Il peut
aussi être lancé à la main (Actions > Déploiement Hostinger > Run workflow).

### Manuelle

```sh
flutter build web --release
```

Envoyez le contenu de `build/web` (pas le dossier lui-même) dans le dossier
`public_html` de l'hébergement, à la racine du domaine. L'application utilise
des adresses à `#` (par exemple `/#/favoris`, `/#/domaine-1`) : aucune règle de
redirection n'est nécessaire. Activez HTTPS sur le domaine. Complétez les
mentions légales (éditeur et hébergeur) dans `lib/information_screen.dart`
avant l'envoi.

## Organisation

- `lib/shield_merge_game.dart` propose le widget autonome `ShieldMergeGame`.
  Il permet d'ajouter des parades de base (niveau 1) et de fusionner deux
  éléments de même niveau en une riposte plus élaborée, sans limite de niveau ;
  leur état est sauvegardé localement, séparément de la progression.
  `lib/shield_merge_content.dart` génère localement des formulations provisoires
  à personnaliser.   Il est accessible depuis l'accueil
   (« Fusion de parades », `lib/shield_merge_screen.dart`).
- `lib/module_screen.dart` fonctionne en duel chronométré (60 s par scénario,
  réglable via `MyApp(duelSeconds:)`, désactivé si `null`). La jauge de bouclier
  (`lib/duel_hud.dart`, état de session dans `ProgressController`) gagne 20 %
  par bonne réponse et perd 25 % par mauvaise réponse ou temps écoulé. La
  réussite déclenche une animation et un retour sonore/haptique système, dont la
  disponibilité dépend de la plateforme (souvent muet sur le web).
- `lib/game_widgets.dart` fournit `GameCard` (carte interactive avec effet
  d'appui et retour haptique/sonore, qui remplace les listes) et `GameAvatar`
  (avatar dont l'expression réagit au duel). `lib/league.dart` définit les
  ligues (Bronze à Diamant, 10 pts par scénario réussi) et le défi quotidien
  (+25 pts, change chaque jour, sauvegardé localement avec la progression).
- `lib/scenarios.dart` définit les domaines, les thèmes et leurs contenus. Chaque
  scénario doit avoir exactement trois réponses, dont une seule marquée
  `isTempered`, ainsi qu'une explication. Les identifiants des scénarios et
  des phrases doivent être uniques et rester stables pour conserver les
  scores et les favoris. Les contenus d'origine sont réutilisés par identifiant
  dans leur nouveau domaine.
- `lib/additional_scenarios.dart` contient les scénarios supplémentaires,
  regroupés par identifiant de thème.
- `lib/home_screen.dart` affiche les domaines ; `lib/domain_screen.dart`
  affiche les thèmes de chaque domaine.
- `lib/module_screen.dart` gère la sélection, la validation et la progression
  dans le module. La position dans un module n'est pas enregistrée.
- `lib/progress.dart` gère la persistance locale du score, des favoris et
  des confidences ; `lib/private_notes_screen.dart` gère leur consultation,
  modification et suppression ;
  `lib/favorites_screen.dart` affiche les éléments enregistrés.
- `lib/search_screen.dart` permet de rechercher et d'ouvrir un scénario ;
  `lib/information_screen.dart` présente l'aide et les informations légales.
