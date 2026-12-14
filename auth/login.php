<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

if (current_user() !== null) {
    redirect(safe_next());
}

$error = null;
$email = '';
$next = safe_next('');
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    require_post_with_csrf();
    $email = strtolower(trim((string) ($_POST['email'] ?? '')));
    $password = (string) ($_POST['password'] ?? '');

    if (too_many_attempts($email)) {
        $error = 'Trop de tentatives. Réessayez dans ' . (int) config('lockout_minutes') . ' minutes.';
    } else {
        $stmt = db()->prepare('SELECT id, password_hash FROM users WHERE email = ?');
        $stmt->execute([$email]);
        $user = $stmt->fetch();
        // Si l'e-mail est inconnu, on hache quand même pour que la durée de
        // réponse ne révèle pas l'existence du compte.
        if ($user === false) {
            password_hash($password, PASSWORD_DEFAULT);
            $valid = false;
        } else {
            $valid = password_verify($password, $user['password_hash']);
        }

        if ($valid) {
            clear_attempts($email);
            if (password_needs_rehash($user['password_hash'], PASSWORD_DEFAULT)) {
                db()->prepare('UPDATE users SET password_hash = ? WHERE id = ?')
                    ->execute([password_hash($password, PASSWORD_DEFAULT), $user['id']]);
            }
            db()->prepare('UPDATE users SET last_login_at = UTC_TIMESTAMP() WHERE id = ?')
                ->execute([$user['id']]);
            log_in((int) $user['id']);
            redirect(safe_next());
        }
        record_failed_attempt($email);
        $error = 'E-mail ou mot de passe incorrect.';
    }
}

render_header('Connexion');
if ($error !== null) {
    echo '<p class="error">' . e($error) . '</p>';
}
?>
<form method="post" action="login.php">
    <?= csrf_field() ?>
    <input type="hidden" name="next" value="<?= e($next) ?>">
    <label for="email">Adresse e-mail</label>
    <input id="email" name="email" type="email" required autocomplete="email" value="<?= e($email) ?>">
    <label for="password">Mot de passe</label>
    <input id="password" name="password" type="password" required autocomplete="current-password">
    <button type="submit">Se connecter</button>
</form>
<p><a href="forgot_password.php">Mot de passe oublié ?</a></p>
<?php render_footer();
