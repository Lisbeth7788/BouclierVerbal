<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

if (current_user() !== null) {
    redirect('dashboard.php');
}

$error = null;
$email = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    require_post_with_csrf();
    $email = strtolower(trim((string) ($_POST['email'] ?? '')));
    $password = (string) ($_POST['password'] ?? '');
    $confirm = (string) ($_POST['confirm'] ?? '');

    if (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 255) {
        $error = 'Adresse e-mail invalide.';
    } else {
        $error = validate_password($password, $confirm);
    }

    if ($error === null) {
        try {
            // Le rôle n'est pas fourni : la base applique « user » par défaut.
            $stmt = db()->prepare('INSERT INTO users (email, password_hash) VALUES (?, ?)');
            $stmt->execute([$email, password_hash($password, PASSWORD_DEFAULT)]);
            log_in((int) db()->lastInsertId());
            redirect('dashboard.php');
        } catch (PDOException $exception) {
            // 23000 : e-mail déjà utilisé. Message volontairement vague.
            $error = $exception->getCode() === '23000'
                ? 'Impossible de créer ce compte. Essayez de vous connecter ou de réinitialiser votre mot de passe.'
                : 'Une erreur est survenue. Réessayez plus tard.';
        }
    }
}

render_header('Inscription');
if ($error !== null) {
    echo '<p class="error">' . e($error) . '</p>';
}
?>
<form method="post" action="register.php" autocomplete="on">
    <?= csrf_field() ?>
    <label for="email">Adresse e-mail</label>
    <input id="email" name="email" type="email" required maxlength="255" autocomplete="email" value="<?= e($email) ?>">
    <label for="password">Mot de passe (<?= (int) config('password_min_length') ?> caractères minimum)</label>
    <input id="password" name="password" type="password" required autocomplete="new-password">
    <label for="confirm">Confirmer le mot de passe</label>
    <input id="confirm" name="confirm" type="password" required autocomplete="new-password">
    <button type="submit">Créer mon compte</button>
</form>
<?php render_footer();
