<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

require_admin();
$users = db()->query('SELECT id, email, role, created_at, last_login_at FROM users ORDER BY id')->fetchAll();
render_header('Administration');
?>
<table>
    <tr><th>#</th><th>E-mail</th><th>Rôle</th><th>Dernière connexion</th></tr>
    <?php foreach ($users as $row): ?>
        <tr>
            <td><?= (int) $row['id'] ?></td>
            <td><?= e($row['email']) ?></td>
            <td><?= e($row['role']) ?></td>
            <td><?= e((string) ($row['last_login_at'] ?? '—')) ?></td>
        </tr>
    <?php endforeach; ?>
</table>
<?php render_footer();
