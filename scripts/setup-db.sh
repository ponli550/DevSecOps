#!/bin/bash
# Run on the web server. Creates the app DB user with a random password and writes /etc/case-notes.env.
# Only the RDS admin password is typed (hidden). The app password is never printed.
set -euo pipefail
HOST="${1:?usage: setup-db.sh <rds-endpoint> [schema.sql]}"
SCHEMA="${2:-/tmp/schema.sql}"
SQL=(mariadb --ssl-ca=/opt/rds-ca/global-bundle.pem --ssl-verify-server-cert -h "$HOST" -u dbadmin)

read -r -s -p "DB admin password: " MYSQL_PWD; echo
export MYSQL_PWD
APP_PW=$(openssl rand -hex 16)

"${SQL[@]}" -e "CREATE USER IF NOT EXISTS 'appuser'@'%' IDENTIFIED BY '$APP_PW' REQUIRE SSL; ALTER USER 'appuser'@'%' IDENTIFIED BY '$APP_PW' REQUIRE SSL;"
"${SQL[@]}" < "$SCHEMA"
unset MYSQL_PWD

umask 077
printf 'DB_HOST=%s\nDB_NAME=casenotes\nDB_USER=appuser\nDB_PASS=%s\n' "$HOST" "$APP_PW" | sudo tee /etc/case-notes.env >/dev/null
sudo chown root:apache /etc/case-notes.env
sudo chmod 640 /etc/case-notes.env
echo "done: appuser created, schema applied, /etc/case-notes.env written"
