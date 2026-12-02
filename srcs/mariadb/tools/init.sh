#!/bin/bash
set -euo pipefail

: "${MYSQL_DATABASE:?MYSQL_DATABASE is required}"
: "${MYSQL_USER:?MYSQL_USER is required}"
: "${MYSQL_ROOT_PASSWORD_FILE:?MYSQL_ROOT_PASSWORD_FILE is required}"
: "${MYSQL_PASSWORD_FILE:?MYSQL_PASSWORD_FILE is required}"

if [ ! -r "$MYSQL_ROOT_PASSWORD_FILE" ] || [ ! -r "$MYSQL_PASSWORD_FILE" ]; then
    echo "MariaDB password secret files are not readable" >&2
    exit 1
fi
MYSQL_ROOT_PASSWORD="$(cat "$MYSQL_ROOT_PASSWORD_FILE")"
MYSQL_PASSWORD="$(cat "$MYSQL_PASSWORD_FILE")"
if [ -z "$MYSQL_ROOT_PASSWORD" ] || [ -z "$MYSQL_PASSWORD" ]; then
    echo "MariaDB password secrets must not be empty" >&2
    exit 1
fi

if [[ ! "$MYSQL_DATABASE" =~ ^[A-Za-z0-9_]+$ ]]; then
    echo "MYSQL_DATABASE may contain only letters, numbers and underscores" >&2
    exit 1
fi
if [[ ! "$MYSQL_USER" =~ ^[A-Za-z0-9_]+$ ]]; then
    echo "MYSQL_USER may contain only letters, numbers and underscores" >&2
    exit 1
fi

escape_sql_string()
{
    printf '%s' "$1" | sed "s/'/''/g"
}

ROOT_PASSWORD_SQL="$(escape_sql_string "$MYSQL_ROOT_PASSWORD")"
DB_PASSWORD_SQL="$(escape_sql_string "$MYSQL_PASSWORD")"
DATADIR=/var/lib/mysql
INIT_SQL=/run/mysqld/init.sql

mkdir -p "$DATADIR" /run/mysqld
chown mysql:mysql /run/mysqld
if [ ! -d "$DATADIR/mysql" ]; then
    chown -R mysql:mysql "$DATADIR"
    mariadb-install-db \
        --user=mysql \
        --datadir="$DATADIR" \
        --auth-root-authentication-method=normal \
        --skip-test-db >/dev/null
fi

cat > "$INIT_SQL" <<SQL
ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASSWORD_SQL}';
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD_SQL}';
ALTER USER '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD_SQL}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
SQL
chown mysql:mysql "$INIT_SQL"
chmod 600 "$INIT_SQL"

exec /usr/sbin/mariadbd \
    --user=mysql \
    --datadir="$DATADIR" \
    --init-file="$INIT_SQL" \
    --console
