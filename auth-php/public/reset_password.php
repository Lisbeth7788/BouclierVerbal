<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

$token = (string) ($_POST['token'] ?? $_GET['token'] ?? '');
$reset = false;
if (preg_match('/^[0-9a-f]{64}$/', $token) === 1) {
    $stmt = db()->prepare(
        'SELECT id, user_id FROM password_resets
         WHERE token_hash = ? AND used_at IS NULL AND expires_at > UTC_TIMESTAMP()'
    );
    $stmt->execute([hash('sha256', $token)]);
    $reset = $stmt->fetch();
}

$error = null;
if ($reset !== false && $reset !== null && $_SERVER['REQUEST_METHOD'] === 'POST') {
    require_post_with_csrf();
    $error = validate_password((string) ($_POST['password'] ?? ''), (string) ($_POST['confirm'] ?? ''));
    if ($error === null) {
        $pdo = db();
        $pdo->beginTransaction();
        $pdo->prepare('UPDATE users SET password_hash = ? WHERE id = ?')
            ->execute([password_hash((string) $_POST['password'], PASSWORD_DEFAULT), $reset['user_id']]);
        $pdo->prepare('DELETE FROM password_resets WHERE user_id = ?')->execute([$reset['user_id']]);
        $pdo->commit();
        reset_session();
        flash('Mot de passe modifié. Vous pouvez vous connecter.');
        redirect('login.php');
    }
}

render_header('Nouveau mot de passe');
if (!$reset) {
    echo '<p class="error">Ce lien est invalide ou a expiré.</p>'
        . '<p><a href="forgot_password.php">Demander un nouveau lien</a></p>';
    render_footer();
    exit;
}
if ($error !== null) {
    echo '<p class="error">' . e($error) . '</p>';
}
?>
<form method="post" action="reset_password.php">
    <?= csrf_field() ?>
    <input type="hidden" name="token" value="<?= e($token) ?>">
    <label for="password">Nouveau mot de passe (<?= (int) config('password_min_length') ?> caractères minimum)</label>
    <input id="password" name="password" type="password" required autocomplete="new-password">
    <label for="confirm">Confirmer le mot de passe</label>
    <input id="confirm" name="confirm" type="password" required autocomplete="new-password">
    <button type="submit">Enregistrer</button>
</form>
<?php render_footer();
