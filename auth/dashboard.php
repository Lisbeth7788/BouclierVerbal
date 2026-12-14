<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

$user = require_login();
render_header('Mon espace');
?>
<p>Connecté en tant que <strong><?= e($user['email']) ?></strong> (rôle : <?= e($user['role']) ?>).</p>
<p>Vous serez déconnecté après <?= (int) (config('idle_timeout') / 60) ?> minutes d'inactivité.</p>
<p><a href="/">Retour à l'application</a></p>
<?php render_footer();
