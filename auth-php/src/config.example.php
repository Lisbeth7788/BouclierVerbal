<?php
// Copiez ce fichier en config.php et renseignez vos valeurs.
// config.php est ignoré par git : ne publiez jamais vos identifiants.
return [
    'db' => [
        'host' => 'localhost',
        'port' => 3306,
        'name' => 'nom_de_la_base',
        'user' => 'utilisateur_mysql',
        'password' => 'mot_de_passe_mysql',
    ],
    // Adresse publique du site, sans « / » final.
    'base_url' => 'https://exemple.fr/auth',
    'mail_from' => 'ne-pas-repondre@exemple.fr',
    // 'mail' envoie un vrai e-mail ; 'log' écrit le message dans storage/mail.log (développement).
    'mail_mode' => 'mail',
    // Déconnexion automatique après cette durée sans activité (secondes).
    'idle_timeout' => 1800,
    // Durée maximale d'une session, même active (secondes).
    'absolute_timeout' => 28800,
    'password_min_length' => 10,
    'max_login_attempts' => 5,
    'lockout_minutes' => 15,
    'reset_minutes' => 60,
];
