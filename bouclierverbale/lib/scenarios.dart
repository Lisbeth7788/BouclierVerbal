import 'package:flutter/material.dart';

part 'additional_scenarios.dart';

class ResponseOption {
  const ResponseOption(this.text, {this.isTempered = false});

  final String text;
  final bool isTempered;
}

class Scenario {
  const Scenario({
    required this.id,
    required this.situation,
    required this.options,
    required this.explanation,
  });

  final String id;
  final String situation;
  final List<ResponseOption> options;
  final String explanation;

  ResponseOption get temperedOption =>
      options.singleWhere((option) => option.isTempered);
}

class UsefulPhrase {
  const UsefulPhrase(this.id, this.text);

  final String id;
  final String text;
}

class TrainingModule {
  const TrainingModule({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.scenarios,
    required this.phrases,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final List<Scenario> scenarios;
  final List<UsefulPhrase> phrases;
}

class LifeDomain {
  const LifeDomain({
    required this.title,
    required this.description,
    required this.icon,
    required this.modules,
  });

  final String title;
  final String description;
  final IconData icon;
  final List<TrainingModule> modules;
}

const _originalModules = <TrainingModule>[
  TrainingModule(
    id: 'original-travail',
    title: 'Critiques au travail',
    description: 'Accueillir les remarques sans se laisser dévaloriser.',
    icon: Icons.work_outline,
    scenarios: [
      Scenario(
        id: 'travail-generalisation',
        situation:
            'En réunion, un collègue dit : « Ton travail est toujours bâclé. »',
        options: [
          ResponseOption('« Tu ne fais jamais rien correctement non plus ! »'),
          ResponseOption(
            '« Peux-tu préciser ce qui pose problème ? Nous pourrons '
            'chercher une solution. »',
            isTempered: true,
          ),
          ResponseOption('« Tu as raison, je suis incapable de bien faire. »'),
        ],
        explanation:
            'Demander un exemple précis permet de discuter du travail sans '
            'accepter une généralisation ni attaquer en retour.',
      ),
      Scenario(
        id: 'travail-lenteur',
        situation:
            'Votre responsable déclare devant l’équipe : « Tu es trop lent. »',
        options: [
          ResponseOption(
            '« Je vais travailler sans pause pour me rattraper. »',
          ),
          ResponseOption('« C’est ta faute si le projet est en retard ! »'),
          ResponseOption(
            '« Parlons des priorités et du délai attendu, si possible en privé. »',
            isTempered: true,
          ),
        ],
        explanation:
            'La réponse propose une discussion concrète et pose une limite '
            'sur le cadre de l’échange.',
      ),
      Scenario(
        id: 'travail-erreur',
        situation: 'Un collègue dit : « Avec toi, on ne peut jamais éviter les erreurs. »',
        options: [
          ResponseOption('« Tes erreurs sont bien pires que les miennes ! »'),
          ResponseOption(
            '« Regardons cette erreur et ce que nous pouvons corriger ensemble. »',
            isTempered: true,
          ),
          ResponseOption('« Je ne devrais plus participer à ce projet. »'),
        ],
        explanation:
            'Revenir à une erreur précise aide à trouver une solution sans '
            'accepter une accusation générale.',
      ),
      Scenario(
        id: 'travail-idee',
        situation: 'Votre proposition est écartée avec cette remarque : « Tu n’as aucune expérience. »',
        options: [
          ResponseOption(
            '« Quels aspects de ma proposition faudrait-il revoir ? »',
            isTempered: true,
          ),
          ResponseOption('« Tu ne mérites pas ton poste ! »'),
          ResponseOption('« Je ne proposerai plus jamais rien. »'),
        ],
        explanation:
            'Demander un retour sur la proposition recentre la conversation '
            'sur des éléments utiles.',
      ),
      Scenario(
        id: 'travail-reunion',
        situation: 'En réunion, quelqu’un vous interrompt : « Tu parles pour ne rien dire. »',
        options: [
          ResponseOption('« C’est toi qui n’as rien d’intéressant à dire ! »'),
          ResponseOption(
            '« J’aimerais terminer mon point, puis je serai à l’écoute de tes remarques. »',
            isTempered: true,
          ),
          ResponseOption('« Je ne prendrai plus jamais la parole. »'),
        ],
        explanation:
            'Demander à terminer votre intervention affirme votre place tout '
            'en laissant de l’espace aux remarques.',
      ),
      Scenario(
        id: 'travail-comparaison',
        situation: 'Un collègue vous compare à une autre personne : « Elle fait tout mieux que toi. »',
        options: [
          ResponseOption(
            '« Alors travaille avec elle et laisse-moi tranquille ! »',
          ),
          ResponseOption('« Je dois être parfait pour mériter ma place. »'),
          ResponseOption(
            '« Si tu as une remarque sur mon travail, parlons d’un point précis. »',
            isTempered: true,
          ),
        ],
        explanation:
            'La réponse invite à formuler une critique concrète plutôt '
            'qu’à entretenir une comparaison dévalorisante.',
      ),
    ],
    phrases: [
      UsefulPhrase(
        'travail-precisions',
        '« Quel point précis souhaiterais-tu que j’améliore ? »',
      ),
      UsefulPhrase(
        'travail-prive',
        '« Je suis disponible pour en parler calmement, en privé. »',
      ),
      UsefulPhrase(
        'travail-priorites',
        '« Convenons ensemble des priorités et du délai. »',
      ),
    ],
  ),
  TrainingModule(
    id: 'original-proches',
    title: 'Famille et proches',
    description: 'Exprimer ses limites dans les relations personnelles.',
    icon: Icons.people_outline,
    scenarios: [
      Scenario(
        id: 'proches-egoisme',
        situation: 'Un proche vous dit : « Tu ne penses jamais aux autres. »',
        options: [
          ResponseOption(
            '« Je comprends que tu sois contrarié. Peux-tu me dire ce '
            'qui t’a blessé ? »',
            isTempered: true,
          ),
          ResponseOption('« C’est toi qui es égoïste ! »'),
          ResponseOption('« Je vais toujours faire ce que tu veux. »'),
        ],
        explanation:
            'Reconnaître le ressenti et demander des précisions ouvre le '
            'dialogue sans renoncer à ses propres besoins.',
      ),
      Scenario(
        id: 'proches-apparence',
        situation: 'Lors d’un repas, un proche critique votre apparence devant tout le monde.',
        options: [
          ResponseOption('« Et toi, tu t’es regardé ? »'),
          ResponseOption('« D’accord, je vais changer pour te plaire. »'),
          ResponseOption(
            '« Je ne souhaite pas de commentaires sur mon apparence. '
            'Changeons de sujet. »',
            isTempered: true,
          ),
        ],
        explanation:
            'Une limite claire et respectueuse indique ce qui n’est pas '
            'acceptable sans humilier l’autre.',
      ),
      Scenario(
        id: 'proches-choix',
        situation: 'Un membre de votre famille dit : « Tes choix de vie sont absurdes. »',
        options: [
          ResponseOption('« Tes choix à toi sont bien plus absurdes ! »'),
          ResponseOption('« Je vais changer de vie pour te satisfaire. »'),
          ResponseOption(
            '« Je sais que tu vois les choses autrement, mais cette décision m’appartient. »',
            isTempered: true,
          ),
        ],
        explanation:
            'Vous reconnaissez le désaccord tout en affirmant votre autonomie.',
      ),
      Scenario(
        id: 'proches-disponibilite',
        situation: 'Un ami reproche : « Si tu étais vraiment mon ami, tu serais toujours disponible. »',
        options: [
          ResponseOption('« Tu es trop exigeant, débrouille-toi seul ! »'),
          ResponseOption(
            '« Je tiens à toi, mais je ne suis pas toujours disponible. '
            'Cherchons un moment qui nous convienne. »',
            isTempered: true,
          ),
          ResponseOption('« Je vais annuler tous mes projets pour toi. »'),
        ],
        explanation:
            'Cette réponse montre de l’attention sans promettre une '
            'disponibilité illimitée.',
      ),
    ],
    phrases: [
      UsefulPhrase(
        'proches-fait',
        '« Je préfère que nous parlions d’un fait précis. »',
      ),
      UsefulPhrase(
        'proches-limite',
        '« Ce commentaire me met mal à l’aise ; merci de ne pas le répéter. »',
      ),
      UsefulPhrase(
        'proches-pause',
        '« Je souhaite faire une pause et reprendre cette discussion plus tard. »',
      ),
    ],
  ),
  TrainingModule(
    id: 'original-social',
    title: 'Vie sociale et en ligne',
    description: 'Réagir aux moqueries et aux commentaires blessants.',
    icon: Icons.forum_outlined,
    scenarios: [
      Scenario(
        id: 'social-idee',
        situation: 'Dans un groupe, quelqu’un se moque de votre idée : « Quelle idée ridicule ! »',
        options: [
          ResponseOption('« Tu es ridicule toi-même ! »'),
          ResponseOption(
            '« Tu peux ne pas être d’accord, mais parlons de l’idée sans moquerie. »',
            isTempered: true,
          ),
          ResponseOption('« J’aurais dû me taire ; mon idée ne vaut rien. »'),
        ],
        explanation:
            'Cette réponse accepte le désaccord tout en demandant un échange '
            'respectueux.',
      ),
      Scenario(
        id: 'social-insulte',
        situation: 'En ligne, une personne écrit : « Tu ne comprends rien, tais-toi. »',
        options: [
          ResponseOption('« Je vais t’insulter jusqu’à ce que tu t’excuses. »'),
          ResponseOption(
            '« Je dois répondre immédiatement pour me justifier. »',
          ),
          ResponseOption(
            '« Je veux bien discuter du sujet, mais pas recevoir d’insultes. »',
            isTempered: true,
          ),
        ],
        explanation:
            'Poser une limite est possible sans prolonger l’escalade. Vous '
            'pouvez aussi quitter la conversation ou signaler le message.',
      ),
      Scenario(
        id: 'social-blague',
        situation: 'Une personne fait une blague à vos dépens puis dit : « Tu n’as aucun humour. »',
        options: [
          ResponseOption(
            '« Cette blague me met mal à l’aise. Merci de ne pas la répéter. »',
            isTempered: true,
          ),
          ResponseOption('« Je vais me moquer de toi devant tout le monde. »'),
          ResponseOption('« Tu peux continuer, même si cela me blesse. »'),
        ],
        explanation:
            'Exprimer son ressenti et une limite précise permet de réagir '
            'sans rendre la moquerie.',
      ),
      Scenario(
        id: 'social-exclusion',
        situation: 'Quelqu’un vous dit devant le groupe : « Personne ne veut de toi ici. »',
        options: [
          ResponseOption('« Je vais tous vous humilier en retour. »'),
          ResponseOption('« Je mérite d’être exclu de partout. »'),
          ResponseOption(
            '« Ce propos est blessant. Je préfère m’éloigner de cet échange. »',
            isTempered: true,
          ),
        ],
        explanation:
            'Nommer le propos et quitter l’échange protège votre limite sans '
            'avoir à convaincre la personne.',
      ),
    ],
    phrases: [
      UsefulPhrase(
        'social-desaccord',
        '« Nous pouvons être en désaccord sans nous attaquer. »',
      ),
      UsefulPhrase(
        'social-ton',
        '« Je ne poursuivrai pas cet échange sur ce ton. »',
      ),
      UsefulPhrase(
        'social-recul',
        '« Je prends du recul ; je répondrai si je le souhaite. »',
      ),
    ],
  ),
];

Scenario _originalScenario(String id) => _originalModules
    .expand((module) => module.scenarios)
    .singleWhere((scenario) => scenario.id == id);

UsefulPhrase _originalPhrase(String id) => _originalModules
    .expand((module) => module.phrases)
    .singleWhere((phrase) => phrase.id == id);

Scenario _scenario({
  required String id,
  required String situation,
  required String calm,
  required String aggressive,
  required String withdrawn,
  required String explanation,
  required int calmIndex,
}) {
  final options = [ResponseOption(aggressive), ResponseOption(withdrawn)]
    ..insert(calmIndex, ResponseOption(calm, isTempered: true));
  return Scenario(
    id: id,
    situation: situation,
    options: options,
    explanation: explanation,
  );
}

final _baseDomains = <LifeDomain>[
  LifeDomain(
    title: 'Professionnel',
    description: 'Faire face aux critiques et trouver sa place au travail.',
    icon: Icons.work_outline_rounded,
    modules: [
      TrainingModule(
        id: 'travail-critiques',
        title: 'Critiques et retours',
        description: 'Transformer une remarque générale en échange concret.',
        icon: Icons.fact_check_outlined,
        scenarios: [
          _originalScenario('travail-generalisation'),
          _originalScenario('travail-lenteur'),
          _originalScenario('travail-erreur'),
        ],
        phrases: [
          _originalPhrase('travail-precisions'),
          _originalPhrase('travail-prive'),
          _originalPhrase('travail-priorites'),
        ],
      ),
      TrainingModule(
        id: 'travail-place',
        title: 'Prendre sa place',
        description: 'Défendre ses idées sans attaquer les autres.',
        icon: Icons.record_voice_over_outlined,
        scenarios: [
          _originalScenario('travail-idee'),
          _originalScenario('travail-reunion'),
          _originalScenario('travail-comparaison'),
        ],
        phrases: const [
          UsefulPhrase(
            'travail-parole',
            '« J’aimerais terminer mon point avant d’écouter vos remarques. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Personnel',
    description: 'Protéger ses choix, son rythme et ses limites.',
    icon: Icons.spa_outlined,
    modules: [
      TrainingModule(
        id: 'personnel-choix',
        title: 'Choix personnels',
        description: 'Répondre aux jugements sur ses décisions.',
        icon: Icons.explore_outlined,
        scenarios: [
          _scenario(
            id: 'personnel-parcours',
            situation: 'Une connaissance critique votre parcours : « Tu aurais dû faire comme tout le monde. »',
            calm: '« Mon parcours est différent, et je préfère choisir ce qui me convient. »',
            aggressive: '« Ta vie est sans intérêt, tu n’as rien à dire ! »',
            withdrawn:
                '« Je vais abandonner mes projets pour faire comme toi. »',
            explanation:
                'Vous affirmez votre choix sans dévaloriser celui de l’autre.',
            calmIndex: 0,
          ),
          _scenario(
            id: 'personnel-priorites',
            situation:
                'On vous dit : « Tes priorités sont complètement absurdes. »',
            calm: '« Nous avons des priorités différentes. Je te demande de respecter les miennes. »',
            aggressive: '« Tes priorités à toi sont nulles ! »',
            withdrawn: '« Je vais renoncer à tout ce qui compte pour moi. »',
            explanation: 'Reconnaître la différence ne vous oblige pas à accepter le mépris.',
            calmIndex: 2,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'personnel-choix',
            '« Je comprends ton avis ; ce choix m’appartient. »',
          ),
        ],
      ),
      TrainingModule(
        id: 'personnel-rythme',
        title: 'Rythme et limites',
        description: 'Exprimer ses besoins face aux pressions.',
        icon: Icons.self_improvement_outlined,
        scenarios: [
          _scenario(
            id: 'personnel-repos',
            situation: 'On vous reproche de vous reposer : « Tu es vraiment paresseux. »',
            calm: '« J’ai besoin de repos et je choisis de prendre ce temps. »',
            aggressive: '« Occupe-toi de ta vie, tu es insupportable ! »',
            withdrawn: '« Je n’ai pas le droit de me reposer. »',
            explanation:
                'Vous indiquez votre besoin sans vous justifier longuement.',
            calmIndex: 1,
          ),
          _scenario(
            id: 'personnel-refus',
            situation: 'Après votre refus, quelqu’un dit : « Tu es égoïste de dire non. »',
            calm: '« Je comprends ta déception, mais ma réponse reste non. »',
            aggressive: '« Ta demande est stupide, ne me parle plus ! »',
            withdrawn: '« D’accord, je vais accepter même si je ne peux pas. »',
            explanation: 'Une limite peut rester ferme tout en reconnaissant la déception.',
            calmIndex: 0,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'personnel-limite',
            '« Je ne peux pas accepter cette demande. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Social',
    description: 'Gérer les désaccords et les situations de groupe.',
    icon: Icons.groups_outlined,
    modules: [
      TrainingModule(
        id: 'social-desaccords',
        title: 'Moqueries et désaccords',
        description: 'Réagir sans alimenter la moquerie.',
        icon: Icons.forum_outlined,
        scenarios: [
          _originalScenario('social-idee'),
          _originalScenario('social-blague'),
        ],
        phrases: [
          _originalPhrase('social-desaccord'),
          _originalPhrase('social-ton'),
        ],
      ),
      TrainingModule(
        id: 'social-groupe',
        title: 'Place dans le groupe',
        description: 'Réagir aux mises à l’écart et aux comparaisons.',
        icon: Icons.group_outlined,
        scenarios: [
          _originalScenario('social-exclusion'),
          _scenario(
            id: 'social-comparaison',
            situation: 'Dans un groupe, quelqu’un dit : « Les autres sont bien plus intéressants que toi. »',
            calm: '« Cette comparaison est blessante. Je préfère une discussion respectueuse. »',
            aggressive: '« Vous êtes tous inintéressants ! »',
            withdrawn: '« Je n’ai rien à apporter à personne. »',
            explanation:
                'Vous nommez l’effet de la remarque et posez une limite.',
            calmIndex: 2,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'social-place',
            '« Je préfère m’éloigner si les remarques continuent. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Numérique',
    description: 'Faire face aux messages et commentaires blessants.',
    icon: Icons.devices_outlined,
    modules: [
      TrainingModule(
        id: 'numerique-commentaires',
        title: 'Commentaires agressifs',
        description: 'Désamorcer ou quitter un échange en ligne.',
        icon: Icons.comment_outlined,
        scenarios: [
          _originalScenario('social-insulte'),
          _scenario(
            id: 'numerique-provocation',
            situation: 'Sous une publication, une personne écrit : « Ton avis est ridicule, réponds si tu oses. »',
            calm: '« Je n’ai pas à répondre à une provocation. Je peux quitter cet échange. »',
            aggressive: '« Je vais te harceler en retour. »',
            withdrawn: '« Je dois répondre immédiatement pour me défendre. »',
            explanation: 'Ne pas répondre et utiliser les outils de signalement sont des options légitimes.',
            calmIndex: 0,
          ),
        ],
        phrases: [
          _originalPhrase('social-recul'),
          const UsefulPhrase(
            'numerique-signalement',
            '« Je ne poursuis pas cet échange ; je peux aussi le signaler. »',
          ),
        ],
      ),
      TrainingModule(
        id: 'numerique-prive',
        title: 'Vie privée en ligne',
        description: 'Poser des limites sur ses données et sa disponibilité.',
        icon: Icons.lock_outline,
        scenarios: [
          _scenario(
            id: 'numerique-photo',
            situation: 'Quelqu’un partage votre photo sans accord et dit : « Tu exagères, ce n’est rien. »',
            calm: '« Je ne souhaite pas que cette photo soit publiée. Merci de la retirer. »',
            aggressive: '« Je vais publier tes photos pour me venger ! »',
            withdrawn: '« Je dois accepter même si je suis mal à l’aise. »',
            explanation: 'Demander le retrait affirme votre limite ; les outils de la plateforme peuvent aussi aider.',
            calmIndex: 1,
          ),
          _scenario(
            id: 'numerique-disponibilite',
            situation: 'Un contact écrit : « Tu es impoli si tu ne réponds pas tout de suite. »',
            calm: '« Je réponds quand je suis disponible, pas nécessairement immédiatement. »',
            aggressive: '« Je vais t’envoyer des messages toute la nuit ! »',
            withdrawn: '« Je vais rester connecté en permanence. »',
            explanation: 'Vous pouvez choisir quand répondre sans attaquer votre interlocuteur.',
            calmIndex: 2,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'numerique-consentement',
            '« Merci de me demander mon accord avant de publier cela. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Relations de couple',
    description: 'Communiquer ses besoins et ses limites dans le couple.',
    icon: Icons.favorite_border_rounded,
    modules: [
      TrainingModule(
        id: 'couple-reproches',
        title: 'Désaccords et reproches',
        description: 'Parler d’un problème sans accusation générale.',
        icon: Icons.chat_outlined,
        scenarios: [
          _scenario(
            id: 'couple-ecoute',
            situation: 'Votre partenaire dit : « Tu ne m’écoutes jamais. »',
            calm: '« Je vois que tu te sens peu écouté. Parlons d’un moment précis. »',
            aggressive: '« C’est toi qui n’écoutes jamais ! »',
            withdrawn: '« Tout est de ma faute, je ne dirai plus rien. »',
            explanation: 'Reconnaître le ressenti permet de revenir à une situation concrète.',
            calmIndex: 1,
          ),
          _scenario(
            id: 'couple-taches',
            situation:
                'Votre partenaire déclare : « Tu ne fais rien à la maison. »',
            calm: '« Regardons ce que chacun prend en charge et ce qu’on peut réorganiser. »',
            aggressive: '« Tu ne fais jamais rien non plus ! »',
            withdrawn: '« Je vais tout faire seul sans en discuter. »',
            explanation: 'La réponse propose une recherche de solution plutôt qu’un échange de reproches.',
            calmIndex: 0,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'couple-dialogue',
            '« Parlons de ce qui s’est passé et de nos besoins respectifs. »',
          ),
        ],
      ),
      TrainingModule(
        id: 'couple-respect',
        title: 'Respect et espace personnel',
        description: 'Affirmer ses limites et sa sécurité.',
        icon: Icons.shield_outlined,
        scenarios: [
          _scenario(
            id: 'couple-espace',
            situation: 'Votre partenaire dit : « Si tu m’aimais, tu ne voudrais jamais de temps seul. »',
            calm: '« Je tiens à notre relation et j’ai aussi besoin de temps pour moi. »',
            aggressive:
                '« Tu es insupportable, je te punirai en t’ignorant ! »',
            withdrawn: '« Je vais renoncer à tout temps personnel. »',
            explanation: 'Exprimer son besoin d’espace ne remet pas en cause l’affection.',
            calmIndex: 2,
          ),
          _scenario(
            id: 'couple-telephone',
            situation: 'Votre partenaire exige votre téléphone : « Si tu refuses, c’est que tu caches quelque chose. »',
            calm: '« Je souhaite garder mon téléphone privé. Nous pouvons parler de tes inquiétudes sans contrôle. »',
            aggressive: '« Je vais fouiller ton téléphone pour me venger. »',
            withdrawn: '« Je dois donner accès à tous mes échanges pour prouver ma bonne foi. »',
            explanation: 'La vie privée est une limite légitime. Si vous vous sentez en danger, cherchez une aide adaptée.',
            calmIndex: 1,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'couple-espace-phrase',
            '« J’ai besoin que cette limite soit respectée. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Famille',
    description: 'Répondre aux jugements et aux attentes familiales.',
    icon: Icons.home_outlined,
    modules: [
      TrainingModule(
        id: 'famille-commentaires',
        title: 'Commentaires personnels',
        description: 'Poser une limite face aux jugements.',
        icon: Icons.person_outline,
        scenarios: [
          _originalScenario('proches-apparence'),
          _originalScenario('proches-choix'),
        ],
        phrases: [_originalPhrase('proches-limite')],
      ),
      TrainingModule(
        id: 'famille-attentes',
        title: 'Attentes familiales',
        description: 'Parler de ses décisions sans céder à la pression.',
        icon: Icons.diversity_3_outlined,
        scenarios: [
          _scenario(
            id: 'famille-visites',
            situation: 'Un membre de votre famille dit : « Tu ne viens pas assez, tu nous abandonnes. »',
            calm: '« Je tiens à vous, et je dois aussi respecter mes disponibilités. Cherchons une date possible. »',
            aggressive:
                '« Je ne reviendrai jamais, vous êtes insupportables ! »',
            withdrawn: '« Je vais annuler tous mes engagements pour venir. »',
            explanation: 'Vous exprimez votre attachement sans promettre plus que possible.',
            calmIndex: 1,
          ),
          _scenario(
            id: 'famille-tradition',
            situation: 'Un parent déclare : « Si tu ne suis pas notre tradition, tu manques de respect à toute la famille. »',
            calm: '« Je respecte cette tradition, mais je souhaite faire un choix différent. »',
            aggressive: '« Votre tradition est ridicule et vous aussi ! »',
            withdrawn: '« Je n’ai pas le droit de décider autrement. »',
            explanation: 'On peut respecter les autres tout en gardant la liberté de choisir.',
            calmIndex: 0,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'famille-choix',
            '« Je vous entends, mais cette décision m’appartient. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Proches',
    description: 'Préserver ses amitiés et ses limites.',
    icon: Icons.people_outline_rounded,
    modules: [
      TrainingModule(
        id: 'proches-reproches',
        title: 'Reproches entre proches',
        description: 'Clarifier les besoins de chacun.',
        icon: Icons.chat_bubble_outline,
        scenarios: [
          _originalScenario('proches-egoisme'),
          _originalScenario('proches-disponibilite'),
        ],
        phrases: [
          _originalPhrase('proches-fait'),
          _originalPhrase('proches-pause'),
        ],
      ),
      TrainingModule(
        id: 'proches-confiance',
        title: 'Confiance et désaccords',
        description: 'Exprimer un désaccord et protéger une confidence.',
        icon: Icons.handshake_outlined,
        scenarios: [
          _scenario(
            id: 'proches-confidence',
            situation: 'Un ami raconte une confidence et dit : « Tu prends tout trop au sérieux. »',
            calm: '« Cette confidence était privée. J’aimerais que tu me demandes mon accord la prochaine fois. »',
            aggressive: '« Je vais raconter tous tes secrets en retour. »',
            withdrawn:
                '« Je dois accepter que mes confidences soient répétées. »',
            explanation: 'La réponse décrit la limite à respecter sans chercher à se venger.',
            calmIndex: 2,
          ),
          _scenario(
            id: 'proches-desaccord',
            situation: 'Un ami dit : « Si tu n’es pas d’accord avec moi, tu n’es pas un vrai ami. »',
            calm: '« Notre désaccord ne change pas l’importance que j’accorde à notre amitié. »',
            aggressive: '« Tu n’as jamais été un vrai ami ! »',
            withdrawn: '« Je vais toujours être d’accord avec toi. »',
            explanation: 'Une amitié peut laisser de la place à des opinions différentes.',
            calmIndex: 0,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'proches-confiance',
            '« J’ai besoin que ce que je te confie reste privé. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Voisinage',
    description: 'Gérer les tensions de la vie de quartier ou d’immeuble.',
    icon: Icons.apartment_outlined,
    modules: [
      TrainingModule(
        id: 'voisin-vie-commune',
        title: 'Bruit et vie commune',
        description: 'Chercher des solutions concrètes avec ses voisins.',
        icon: Icons.volume_up_outlined,
        scenarios: [
          _scenario(
            id: 'voisin-bruit',
            situation: 'Un voisin vous accuse : « Vous faites toujours du bruit, vous êtes insupportable. »',
            calm: '« À quel moment le bruit vous a-t-il gêné ? Voyons ce que nous pouvons faire. »',
            aggressive: '« Je vais faire encore plus de bruit ! »',
            withdrawn: '« Je ne ferai plus aucun bruit chez moi. »',
            explanation: 'Demander des précisions permet de chercher une solution réaliste.',
            calmIndex: 1,
          ),
          _scenario(
            id: 'voisin-espaces',
            situation: 'Dans le hall, un voisin dit : « Vous salissez toujours les parties communes. »',
            calm: '« Pouvez-vous me dire ce que vous avez remarqué pour que nous clarifiions la situation ? »',
            aggressive: '« C’est vous qui salissez tout ! »',
            withdrawn: '« Je vais nettoyer seul tous les jours. »',
            explanation: 'Une demande précise évite de répondre à une accusation générale.',
            calmIndex: 2,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'voisin-precisions',
            '« Pouvez-vous préciser quand cela s’est produit ? »',
          ),
        ],
      ),
      TrainingModule(
        id: 'voisin-tensions',
        title: 'Tensions de voisinage',
        description: 'Garder ses distances si l’échange se tend.',
        icon: Icons.meeting_room_outlined,
        scenarios: [
          _scenario(
            id: 'voisin-insulte',
            situation: 'Un voisin vous interpelle en criant : « Vous êtes impossible à vivre ! »',
            calm: '« Je veux bien en parler calmement, mais je vais partir si vous continuez à crier. »',
            aggressive: '« Crions encore plus fort pour régler ça ! »',
            withdrawn: '« Je dois rester et écouter les cris sans limite. »',
            explanation: 'Une discussion calme est possible, mais vous pouvez vous éloigner si nécessaire.',
            calmIndex: 0,
          ),
          _scenario(
            id: 'voisin-rumeur',
            situation: 'Un voisin relaie une rumeur sur vous et affirme : « Tout le monde le sait. »',
            calm:
                '« Cette affirmation est fausse. Merci de ne pas la répéter. »',
            aggressive: '« Je vais inventer une rumeur sur vous. »',
            withdrawn: '« Je dois me justifier auprès de tout l’immeuble. »',
            explanation: 'Vous rectifiez l’affirmation et demandez qu’elle ne soit pas propagée.',
            calmIndex: 1,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'voisin-calme',
            '« Nous pourrons en reparler quand nous serons plus calmes. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Inconnus',
    description: 'Réagir aux remarques dans les lieux publics.',
    icon: Icons.directions_walk_outlined,
    modules: [
      TrainingModule(
        id: 'inconnu-remarques',
        title: 'Remarques en public',
        description: 'Répondre ou choisir de ne pas engager la discussion.',
        icon: Icons.public_outlined,
        scenarios: [
          _scenario(
            id: 'inconnu-file',
            situation: 'Dans une file, une personne dit : « Vous êtes incapable de faire la queue correctement. »',
            calm: '« Si j’ai mal compris l’ordre de passage, nous pouvons le vérifier calmement. »',
            aggressive: '« Taisez-vous ou je vous pousserai ! »',
            withdrawn: '« Je vais quitter la file même si j’attends depuis longtemps. »',
            explanation: 'Vous proposez de clarifier le problème sans alimenter le conflit.',
            calmIndex: 2,
          ),
          _scenario(
            id: 'inconnu-commentaire',
            situation: 'Dans la rue, une personne inconnue fait une remarque sur votre apparence.',
            calm: '« Je ne souhaite pas de commentaire. » Vous pouvez aussi continuer votre chemin.',
            aggressive: '« Je vais vous suivre pour vous insulter. »',
            withdrawn: '« Je dois rester et répondre à cette personne. »',
            explanation: 'Vous n’êtes pas obligé de répondre ; éloignez-vous si cela vous semble plus sûr.',
            calmIndex: 0,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'inconnu-reponse',
            '« Je ne souhaite pas poursuivre cet échange. »',
          ),
        ],
      ),
      TrainingModule(
        id: 'inconnu-tensions',
        title: 'Échanges tendus',
        description: 'Privilégier la sécurité dans un lieu public.',
        icon: Icons.shield_outlined,
        scenarios: [
          _scenario(
            id: 'inconnu-transport',
            situation: 'Dans les transports, une personne vous dit agressivement : « Vous gênez tout le monde. »',
            calm: '« Je vais vérifier si je peux me déplacer. » Si la personne reste menaçante, éloignez-vous.',
            aggressive: '« Venez me le dire de plus près ! »',
            withdrawn: '« Je dois rester à côté de cette personne quoi qu’il arrive. »',
            explanation: 'Une réponse brève peut clarifier la situation ; votre sécurité reste prioritaire.',
            calmIndex: 1,
          ),
          _scenario(
            id: 'inconnu-insistance',
            situation:
                'Une personne inconnue insiste après votre refus de discuter.',
            calm: '« Non, je ne souhaite pas discuter. » Éloignez-vous et sollicitez de l’aide si nécessaire.',
            aggressive: '« Je vais vous empêcher de partir. »',
            withdrawn: '« Je suis obligé de continuer la conversation. »',
            explanation: 'Vous pouvez répéter votre refus et chercher du soutien si vous ne vous sentez pas en sécurité.',
            calmIndex: 2,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'inconnu-securite',
            '« Je m’éloigne et je demande de l’aide si j’en ai besoin. »',
          ),
        ],
      ),
    ],
  ),
  LifeDomain(
    title: 'Discriminations',
    description: 'Faire face aux remarques racistes ou sexistes.',
    icon: Icons.balance_outlined,
    modules: [
      TrainingModule(
        id: 'discrimination-racisme',
        title: 'Remarques racistes',
        description: 'Poser ses limites face aux propos racistes.',
        icon: Icons.diversity_1_outlined,
        scenarios: [
          _scenario(
            id: 'racisme-stereotype',
            situation: 'Quelqu’un associe votre origine à un stéréotype et dit que « c’est juste une blague ».',
            calm: '« Cette remarque est raciste et me met mal à l’aise. Je te demande d’arrêter. »',
            aggressive:
                '« Je vais t’insulter à mon tour devant tout le monde. »',
            withdrawn: '« Je dois rire même si cette remarque me blesse. »',
            explanation: 'Nommer le propos et poser une limite est une option ; vous pouvez aussi vous éloigner.',
            calmIndex: 0,
          ),
          _scenario(
            id: 'racisme-exclusion',
            situation: 'Une personne affirme que vous ne devriez pas être là à cause de votre origine.',
            calm: '« Cette remarque n’est pas acceptable. Je mets fin à cet échange. »',
            aggressive: '« Je vais vous menacer en retour. »',
            withdrawn: '« Je dois accepter d’être exclu. »',
            explanation: 'Vous pouvez mettre fin à l’échange et solliciter le soutien d’une personne ou d’un service adapté.',
            calmIndex: 1,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'racisme-limite',
            '« Cette remarque est raciste. Je vous demande d’arrêter. »',
          ),
        ],
      ),
      TrainingModule(
        id: 'discrimination-sexisme',
        title: 'Remarques sexistes',
        description: 'Répondre aux stéréotypes et commentaires sexistes.',
        icon: Icons.record_voice_over_outlined,
        scenarios: [
          _scenario(
            id: 'sexisme-competence',
            situation: 'Une personne met en doute votre compétence en raison de votre genre.',
            calm: '« Ma compétence ne dépend pas de mon genre. Parlons des faits. »',
            aggressive:
                '« Les personnes de votre genre sont toutes incapables ! »',
            withdrawn:
                '« Je dois accepter qu’on remette ma compétence en cause. »',
            explanation:
                'La réponse conteste le stéréotype sans en utiliser un autre.',
            calmIndex: 2,
          ),
          _scenario(
            id: 'sexisme-commentaire',
            situation: 'Un commentaire sexiste est fait sur votre corps, puis minimisé comme un compliment.',
            calm: '« Je ne souhaite pas de commentaire sur mon corps. Merci de ne pas recommencer. »',
            aggressive: '« Je vais commenter votre corps pour vous humilier. »',
            withdrawn: '« Je dois remercier la personne, même si je suis mal à l’aise. »',
            explanation: 'Vous pouvez poser une limite claire, partir ou demander de l’aide selon la situation.',
            calmIndex: 1,
          ),
        ],
        phrases: const [
          UsefulPhrase(
            'sexisme-limite',
            '« Ce commentaire est sexiste ; je souhaite qu’il cesse. »',
          ),
        ],
      ),
    ],
  ),
];

final domains = [
  for (final domain in _baseDomains)
    LifeDomain(
      title: domain.title,
      description: domain.description,
      icon: domain.icon,
      modules: [
        for (final module in domain.modules)
          TrainingModule(
            id: module.id,
            title: module.title,
            description: module.description,
            icon: module.icon,
            scenarios: [
              ...module.scenarios,
              ...(_additionalScenarios[module.id] ??
                  (throw StateError('Scénarios manquants pour ${module.id}'))),
            ],
            phrases: module.phrases,
          ),
      ],
    ),
];

final modules = domains
    .expand((domain) => domain.modules)
    .toList(growable: false);
