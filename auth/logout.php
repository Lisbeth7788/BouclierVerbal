<?php
declare(strict_types=1);
require __DIR__ . '/../src/bootstrap.php';

require_post_with_csrf();
reset_session();
flash('Vous êtes déconnecté.');
redirect('login.php');
