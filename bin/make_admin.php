<?php
declare(strict_types=1);

// Usage : php bin/make_admin.php adresse@exemple.fr
if (PHP_SAPI !== 'cli') {
    exit;
}
require __DIR__ . '/../src/bootstrap.php';

$email = strtolower(trim($argv[1] ?? ''));
if ($email === '') {
    fwrite(STDERR, "Usage : php bin/make_admin.php adresse@exemple.fr\n");
    exit(1);
}
$stmt = db()->prepare("UPDATE users SET role = 'admin' WHERE email = ?");
$stmt->execute([$email]);
echo $stmt->rowCount() === 1 ? "$email est maintenant administrateur.\n" : "Aucun compte trouvé pour $email.\n";
