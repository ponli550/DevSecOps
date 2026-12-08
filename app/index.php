<?php
require __DIR__ . '/db.php';

$pdo = db();

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $body = trim($_POST['body'] ?? '');
    if ($body !== '' && mb_strlen($body) <= 500) {
        $pdo->prepare('INSERT INTO notes (body) VALUES (?)')->execute([$body]);
    }
    header('Location: /');
    exit;
}

$notes = $pdo->query('SELECT id, body, created_at FROM notes ORDER BY id DESC LIMIT 50')->fetchAll(PDO::FETCH_ASSOC);
$cipher = $pdo->query("SHOW STATUS LIKE 'Ssl_cipher'")->fetch(PDO::FETCH_NUM)[1] ?? '';
?>
<!doctype html>
<meta charset="utf-8">
<title>case-notes</title>
<h1>case-notes</h1>
<p>DB link: <?= $cipher !== '' ? 'TLS (' . htmlspecialchars($cipher) . ')' : 'NOT ENCRYPTED' ?> &middot; <a href="reports.php">reports</a></p>
<form method="post">
  <input name="body" maxlength="500" size="60" required>
  <button>Add note</button>
</form>
<ul>
<?php foreach ($notes as $n): ?>
  <li><?= htmlspecialchars($n['created_at']) ?> &mdash; <?= htmlspecialchars($n['body']) ?></li>
<?php endforeach; ?>
</ul>
