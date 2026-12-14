# Authentification PHP / MySQL

Inscription, connexion, sessions, rôles (`user` / `admin`), mot de passe oublié et déconnexion automatique.

## Installation

1. Créez une base MySQL (utf8mb4) et importez `sql/schema.sql`.
2. Copiez `src/config.example.php` en `src/config.php` et renseignez la base, `base_url` et `mail_from`. Ce fichier est ignoré par git.
3. Publiez le dossier `public/` comme racine web (ou son contenu dans un sous-dossier, avec `src/`, `bin/` et `storage/` à côté). Les dossiers `src/` et `storage/` contiennent un `.htaccess` qui bloque l'accès web.
4. Activez le HTTPS : le cookie de session est marqué `Secure` dès que la connexion est chiffrée.
5. Pour créer un administrateur : inscrivez-vous, puis `php bin/make_admin.php adresse@exemple.fr`.

## Fonctionnement

- **Lien avec l'application Flutter** : installez le contenu de `public/` dans `/auth/` du même site (avec `src/`, `bin/` et `storage/` à côté, hors de la racine web si possible). L'application lit `/auth/api/me.php` (cookie de session) : sans connexion, les duels et questionnaires affichent « Connexion requise » ; l'accueil, les favoris, les confidences et l'aide restent libres. Après connexion, `login.php?next=/chemin` ramène à l'application (chemins du même site uniquement). En local sans PHP : `flutter run -d chrome --dart-define=REQUIRE_LOGIN=false`.
- **Mots de passe** : `password_hash` (bcrypt/argon2 selon PHP), rehachage automatique si l'algorithme évolue.
- **Rôle** : colonne `users.role`, `user` par défaut. `require_admin()` protège une page (403 sinon).
- **Sessions** : cookie `HttpOnly`, `SameSite=Lax`, identifiant régénéré à la connexion, jeton CSRF sur tous les formulaires.
- **Inactivité** : déconnexion après `idle_timeout` (30 min par défaut) et durée maximale `absolute_timeout` (8 h).
- **Force brute** : verrouillage après `max_login_attempts` échecs par e-mail (et par adresse IP, seuil plus large) pendant `lockout_minutes`.
- **Mot de passe oublié** : lien à usage unique valable `reset_minutes`. Seule l'empreinte SHA-256 du jeton est stockée, et la réponse est identique que le compte existe ou non.
- **E-mails** : `mail()` en production. Avec `mail_mode => 'log'`, les messages sont écrits dans `storage/mail.log` (développement).

## Limites connues

- Changer un mot de passe ne ferme pas les autres sessions déjà ouvertes (stockage des sessions par fichiers).
- Pas de confirmation de l'adresse e-mail à l'inscription.
- Pensez à purger périodiquement `login_attempts` et `password_resets`.
