<?php
declare(strict_types=1);

$configFile = __DIR__ . '/config.php';
if (!is_file($configFile)) {
    http_response_code(500);
    exit('Configuration manquante : copiez src/config.example.php en src/config.php.');
}
$GLOBALS['config'] = require $configFile;

function config(string $key): mixed
{
    return $GLOBALS['config'][$key];
}

function e(string $value): string
{
    return htmlspecialchars($value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $c = config('db');
        $pdo = new PDO(
            "mysql:host={$c['host']};port=" . ($c['port'] ?? 3306) . ";dbname={$c['name']};charset=utf8mb4",
            $c['user'],
            $c['password'],
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]
        );
    }
    return $pdo;
}

function is_https(): bool
{
    return (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
        || ($_SERVER['SERVER_PORT'] ?? '') === '443';
}

function start_secure_session(): void
{
    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');
    session_name('bv_session');
    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'secure' => is_https(),
        'httponly' => true,
        'samesite' => 'Lax',
    ]);
    session_start();

    if (!isset($_SESSION['user_id'])) {
        return;
    }
    $now = time();
    $idle = $now - (int) ($_SESSION['last_activity'] ?? 0);
    $age = $now - (int) ($_SESSION['started_at'] ?? 0);
    if ($idle > config('idle_timeout') || $age > config('absolute_timeout')) {
        reset_session();
        flash('Votre session a expiré. Reconnectez-vous.');
        return;
    }
    $_SESSION['last_activity'] = $now;
}

// Détruit la session courante puis en ouvre une neuve (pour les messages).
function reset_session(): void
{
    $_SESSION = [];
    if (ini_get('session.use_cookies')) {
        $p = session_get_cookie_params();
        setcookie(session_name(), '', [
            'expires' => time() - 3600,
            'path' => $p['path'],
            'secure' => $p['secure'],
            'httponly' => $p['httponly'],
            'samesite' => 'Lax',
        ]);
    }
    session_destroy();
    session_start();
    session_regenerate_id(true);
}

function log_in(int $userId): void
{
    session_regenerate_id(true);
    $_SESSION['user_id'] = $userId;
    $_SESSION['started_at'] = time();
    $_SESSION['last_activity'] = time();
}

function flash(string $message): void
{
    $_SESSION['flash'] = $message;
}

function take_flash(): ?string
{
    $message = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $message;
}

function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf'];
}

function csrf_field(): string
{
    return '<input type="hidden" name="csrf" value="' . e(csrf_token()) . '">';
}

function require_post_with_csrf(): void
{
    $sent = $_POST['csrf'] ?? '';
    if ($_SERVER['REQUEST_METHOD'] !== 'POST'
        || !is_string($sent)
        || !hash_equals(csrf_token(), $sent)) {
        http_response_code(400);
        exit('Requête invalide. Rechargez la page et réessayez.');
    }
}

function redirect(string $path): never
{
    header('Location: ' . $path);
    exit;
}

/**
 * Adresse de retour après connexion (paramètre « next »), limitée aux chemins
 * du même site pour éviter toute redirection vers un site externe.
 */
function safe_next(string $default = 'dashboard.php'): string
{
    $next = (string) ($_POST['next'] ?? $_GET['next'] ?? '');
    if (preg_match('#^/(?![/\\\\])[^\r\n]*$#', $next) === 1) {
        return $next;
    }
    return $default;
}

function current_user(): ?array
{
    static $user = false;
    if ($user === false) {
        $user = null;
        if (isset($_SESSION['user_id'])) {
            $stmt = db()->prepare('SELECT id, email, role FROM users WHERE id = ?');
            $stmt->execute([$_SESSION['user_id']]);
            $user = $stmt->fetch() ?: null;
            if ($user === null) {
                reset_session();
            }
        }
    }
    return $user;
}

function require_login(): array
{
    $user = current_user();
    if ($user === null) {
        redirect('login.php');
    }
    return $user;
}

function require_admin(): array
{
    $user = require_login();
    if ($user['role'] !== 'admin') {
        http_response_code(403);
        render_header('Accès refusé');
        echo '<p class="error">Cette page est réservée aux administrateurs.</p>';
        render_footer();
        exit;
    }
    return $user;
}

function client_ip(): string
{
    return substr((string) ($_SERVER['REMOTE_ADDR'] ?? ''), 0, 45);
}

function too_many_attempts(string $email): bool
{
    $minutes = (int) config('lockout_minutes');
    $stmt = db()->prepare(
        'SELECT
            SUM(email = ?) AS by_email,
            SUM(ip = ?) AS by_ip
         FROM login_attempts
         WHERE attempted_at > (UTC_TIMESTAMP() - INTERVAL ' . $minutes . ' MINUTE)'
    );
    $stmt->execute([$email, client_ip()]);
    $row = $stmt->fetch();
    return (int) $row['by_email'] >= config('max_login_attempts')
        || (int) $row['by_ip'] >= config('max_login_attempts') * 4;
}

function record_failed_attempt(string $email): void
{
    db()->prepare('INSERT INTO login_attempts (email, ip, attempted_at) VALUES (?, ?, UTC_TIMESTAMP())')
        ->execute([$email, client_ip()]);
}

function clear_attempts(string $email): void
{
    db()->prepare('DELETE FROM login_attempts WHERE email = ?')->execute([$email]);
}

function validate_password(string $password, string $confirm): ?string
{
    $min = (int) config('password_min_length');
    if (mb_strlen($password) < $min) {
        return "Le mot de passe doit contenir au moins $min caractères.";
    }
    if ($password !== $confirm) {
        return 'Les deux mots de passe sont différents.';
    }
    return null;
}

function send_mail(string $to, string $subject, string $body): void
{
    if (config('mail_mode') === 'log') {
        $line = '[' . date('c') . "] À : $to\nSujet : $subject\n$body\n\n";
        file_put_contents(__DIR__ . '/../storage/mail.log', $line, FILE_APPEND | LOCK_EX);
        return;
    }
    $headers = 'From: ' . config('mail_from') . "\r\n"
        . "Content-Type: text/plain; charset=UTF-8\r\n";
    mail($to, '=?UTF-8?B?' . base64_encode($subject) . '?=', $body, $headers);
}

function render_header(string $title): void
{
    $user = current_user();
    $flash = take_flash();
    echo '<!DOCTYPE html><html lang="fr"><head><meta charset="UTF-8">'
        . '<meta name="viewport" content="width=device-width, initial-scale=1">'
        . '<title>' . e($title) . ' – Bouclier Verbal</title><style>'
        . 'body{margin:0;background:#120e2b;color:#f4f1ff;font-family:system-ui,sans-serif}'
        . 'main{max-width:420px;margin:40px auto;padding:0 20px}'
        . 'nav{display:flex;gap:16px;justify-content:center;padding:16px;flex-wrap:wrap}'
        . 'a{color:#ffc857}label{display:block;margin:14px 0 4px;font-weight:600}'
        . 'input{width:100%;box-sizing:border-box;padding:12px;border-radius:12px;'
        . 'border:2px solid #5b49c9;background:#241c52;color:#f4f1ff;font-size:16px}'
        . 'button{margin-top:18px;padding:14px 24px;border:0;border-radius:14px;'
        . 'background:#ffc857;color:#2b1d00;font-weight:800;font-size:16px;cursor:pointer}'
        . '.error{color:#ff6b8b}.notice{color:#4de1c1}table{width:100%;border-collapse:collapse}'
        . 'td,th{padding:8px;border-bottom:1px solid #5b49c9;text-align:left}'
        . '</style></head><body><nav>';
    if ($user !== null) {
        echo '<a href="dashboard.php">Mon espace</a>';
        if ($user['role'] === 'admin') {
            echo '<a href="admin.php">Administration</a>';
        }
        echo '<form method="post" action="logout.php" style="margin:0">' . csrf_field()
            . '<button type="submit" style="margin:0;padding:0;background:none;color:#ffc857;'
            . 'font-weight:400;text-decoration:underline">Se déconnecter</button></form>';
    } else {
        echo '<a href="login.php">Connexion</a><a href="register.php">Inscription</a>';
    }
    echo '</nav><main><h1>' . e($title) . '</h1>';
    if ($flash !== null) {
        echo '<p class="notice">' . e($flash) . '</p>';
    }
}

function render_footer(): void
{
    echo '</main></body></html>';
}

start_secure_session();
header('X-Frame-Options: DENY');
header('X-Content-Type-Options: nosniff');
header('Referrer-Policy: same-origin');
header("Content-Security-Policy: default-src 'self'; style-src 'self' 'unsafe-inline'; form-action 'self'");
header('Cache-Control: no-store');
