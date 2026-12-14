class _Subject {
  const _Subject(this.name, this.steps);

  final String name;
  final List<String> steps;
}

const _subjects = [
  _Subject('Travail', [
    'Merci pour ton retour, je note.',
    'C’est une critique, pas un verdict : précise-moi ce qui serait à corriger.',
    'J’entends une remarque sur mon travail, pas un jugement sur ma personne.',
    'Reprenons les faits un à un : ce qui a fonctionné, ce qui a coincé, et ce que nous changeons.',
  ]),
  _Subject('Famille', [
    'Je sais que tu t’inquiètes pour moi.',
    'Merci de ton avis, je l’ai entendu ; la décision m’appartient.',
    'On peut s’aimer et penser différemment : je garde ce choix.',
    'J’en reparlerai à tête reposée, mais pas sur ce ton ni devant tout le monde.',
  ]),
  _Subject('Couple', [
    'J’ai besoin d’un instant pour te répondre calmement.',
    'Quand tu dis « toujours », je ne me reconnais pas ; parlons d’hier précisément.',
    'Je ne cherche pas à gagner cette dispute, je veux que nous nous comprenions.',
    'Reprenons depuis le début : ce que tu as ressenti, ce que je voulais dire, sans nous couper la parole.',
  ]),
  _Subject('Voisinage', [
    'Bonjour, je comprends que cela puisse gêner.',
    'Je préfère qu’on en parle en face plutôt que par petits mots sur le palier.',
    'Cherchons un arrangement qui nous convienne à tous les deux, sans reproches.',
    'Je propose des horaires précis, et sinon nous ferons appel à un médiateur.',
  ]),
  _Subject('Amis', [
    'Je prends ça comme une blague, mais elle ne me fait pas rire.',
    'Entre amis, on peut se taquiner, pas se rabaisser : on arrête ici.',
    'Si ça t’amuse, tant mieux, mais pas moi ; j’attends que tu le comprennes.',
    'Je tiens à notre amitié, et c’est pour ça que je te dis franchement que cette moquerie me blesse.',
  ]),
  _Subject('Numérique', [
    'Je ne réponds pas à chaud.',
    'Un message écrit pèse plus lourd qu’une parole : je te réponds plus tard, posément.',
    'Je ne débats pas à coups de captures d’écran sorties de leur contexte.',
    'J’ai pris du recul : voici ma position en deux phrases, et je quitte la discussion si elle dérape.',
  ]),
  _Subject('Inconnus', [
    'Bonne journée à vous.',
    'Je ne réponds pas à ce ton, mais je veux bien discuter autrement.',
    'Je n’ai pas besoin de votre approbation pour avancer ; bonne continuation.',
    'Votre remarque vous appartient : je choisis de ne pas la porter et de poursuivre mon chemin.',
  ]),
  _Subject('Discrimination', [
    'Ce propos n’est pas acceptable.',
    'Je ne discute pas de ce que je suis, seulement de ce que je fais.',
    'Ce préjugé en dit plus sur ton regard que sur ma valeur.',
    'Je refuse ce propos, et s’il se répète, je le signalerai à la personne compétente.',
  ]),
];

const _stepNames = [
  'Parade de base',
  'Riposte posée',
  'Riposte ferme',
  'Riposte argumentée',
];

// Prolongements ajoutés aux paliers supérieurs pour que chaque niveau reste
// distinct sans limite.
const _twists = [
  'Je reste disponible pour en parler.',
  'Dis-moi ce que tu attends concrètement.',
  'Je te propose une solution vérifiable.',
  'Je préfère avancer plutôt que me justifier.',
  'Prenons une pause avant de continuer.',
  'Je note ton point de vue et j’expose le mien.',
  'Mettons-nous d’accord sur un cadre.',
  'Rien de personnel : je tiens simplement ma limite.',
  'Je reviens vers toi avec une réponse claire.',
  'Choisissons un moment plus calme.',
  'Nous pouvons ne pas être d’accord sans nous blesser.',
  'Je te remercie d’avoir été direct, je le suis aussi.',
];

int _step(int level) => (level - 1) ~/ _subjects.length;

String shieldTitle(int level) {
  if (level < 1) throw ArgumentError.value(level, 'level');
  final step = _step(level);
  final name = step < _stepNames.length
      ? _stepNames[step]
      : 'Riposte experte ${step - _stepNames.length + 1}';
  return '${_subjects[(level - 1) % _subjects.length].name} · $name';
}

String shieldPhrase(int level) {
  if (level < 1) throw ArgumentError.value(level, 'level');
  final step = _step(level);
  final steps = _subjects[(level - 1) % _subjects.length].steps;
  final extras = [
    for (var i = 0; i <= step - steps.length; i++)
      _twists[(level * 5 + i * 7) % _twists.length],
  ];
  return [
    steps[step < steps.length ? step : steps.length - 1],
    ...extras,
  ].join(' ');
}
