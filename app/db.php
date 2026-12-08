<?php
// Connects to RDS over TLS. Settings come from a root-only file outside the web root.
function db(): PDO {
    $cfg = parse_ini_file('/etc/case-notes.env');
    if ($cfg === false) {
        http_response_code(500);
        exit('config missing');
    }
    return new PDO(
        "mysql:host={$cfg['DB_HOST']};dbname={$cfg['DB_NAME']};charset=utf8mb4",
        $cfg['DB_USER'],
        $cfg['DB_PASS'],
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::MYSQL_ATTR_SSL_CA => '/opt/rds-ca/global-bundle.pem',
            PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT => true,
        ]
    );
}
