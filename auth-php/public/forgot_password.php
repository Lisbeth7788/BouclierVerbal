<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

$sent = false;
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    require_post_with_csrf();
    $email = strtolower(trim((string) ($_POST['email'] ?? '')));

    $stmt = db()->prepare('SELECT id FROM users WHERE email = ?');
    $stmt->execute([$email]);
    $user = $stmt->fetch();

    if ($user !== false) {
        $token = bin2hex(random_bytes(32));
        $minutes = (int) config('reset_minutes');
        db()->prepare('DELETE FROM password_resets WHERE user_id = ?')->execute([$user['id']]);
        // Seul l'empreinte du jeton est stockée : une fuite de la base ne permet pas de l'utiliser.
        db()->prepare(
            'INSERT INTO password_resets (user_id, token_hash, expires_at)
             VALUES (?, ?, UTC_TIMESTAMP() + INTERVAL ' . $minutes . ' MINUTE)'
        )->execute([$user['id'], hash('sha256', $token)]);
        $link = config('base_url') . '/reset_password.php?token=' . $token;
        send_mail(
            $email,
            'Réinitialisation de votre mot de passe',
            "Pour choisir un nouveau mot de passe (lien valable $minutes minutes) :\n$link\n\n"
            . "Si vous n'êtes pas à l'origine de cette demande, ignorez ce message."
        );
    }
    // Même réponse que le compte existe ou non, pour ne rien révéler.
    $sent = true;
}

render_header('Mot de passe oublié');
if ($sent) {
    echo '<p class="notice">Si un compte existe pour cette adresse, un e-mail vient d\'être envoyé.</p>';
}
?>
<form method="post" action="forgot_password.php">
    <?= csrf_field() ?>
    <label for="email">Adresse e-mail</label>
    <input id="email" name="email" type="email" required autocomplete="email">
    <button type="submit">Recevoir un lien</button>
</form>
<p><a href="login.php">Retour à la connexion</a></p>
<?php render_footer();
