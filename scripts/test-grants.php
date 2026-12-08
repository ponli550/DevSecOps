<?php
// Run on the web server as the app's own user: sudo -u apache php /tmp/test-grants.php
// Shows what the least-privilege DB user can and cannot do.
require '/var/www/html/db.php';
$pdo = db();
$tests = [
    'SELECT count(*) FROM notes',
    "INSERT INTO notes (body) VALUES ('grant test')",
    'DELETE FROM notes WHERE id = -1',
    'UPDATE notes SET body = body WHERE id = -1',
    'DROP TABLE notes',
    'CREATE TABLE x (i INT)',
];
foreach ($tests as $q) {
    try {
        $pdo->query($q)->closeCursor();
        echo "ALLOWED  $q\n";
    } catch (PDOException $e) {
        echo "DENIED   $q  ->  " . ($e->errorInfo[2] ?? $e->getMessage()) . "\n";
    }
}
