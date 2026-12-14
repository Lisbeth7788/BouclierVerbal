<?php
declare(strict_types=1);
require __DIR__ . '/../../src/bootstrap.php';

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

$user = current_user();
echo json_encode(
    $user === null
        ? ['loggedIn' => false]
        : ['loggedIn' => true, 'email' => $user['email'], 'role' => $user['role']],
    JSON_UNESCAPED_UNICODE
);
