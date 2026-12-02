#!/bin/bash
set -euo pipefail

required_variables=(DB_NAME DB_USER DB_PASSWORD_FILE WP_TITLE WP_ADMIN WP_ADMIN_PASSWORD_FILE WP_ADMIN_EMAIL WP_USER WP_USER_EMAIL WP_USER_PASSWORD_FILE WP_URL)
for variable in "${required_variables[@]}"; do
    if [ -z "${!variable:-}" ]; then
        echo "${variable} is required" >&2
        exit 1
    fi
done

for secret_file in "$DB_PASSWORD_FILE" "$WP_ADMIN_PASSWORD_FILE" "$WP_USER_PASSWORD_FILE"; do
    if [ ! -r "$secret_file" ] || [ ! -s "$secret_file" ]; then
        echo "Required password secret is missing or empty: ${secret_file}" >&2
        exit 1
    fi
done
DB_PASSWORD="$(cat "$DB_PASSWORD_FILE")"
WP_ADMIN_PASSWORD="$(cat "$WP_ADMIN_PASSWORD_FILE")"
WP_USER_PASSWORD="$(cat "$WP_USER_PASSWORD_FILE")"

if [[ "${WP_ADMIN,,}" == *admin* ]]; then
    echo "WP_ADMIN must not contain the word 'admin'" >&2
    exit 1
fi
if [ "$WP_ADMIN" = "$WP_USER" ]; then
    echo "WP_ADMIN and WP_USER must be different accounts" >&2
    exit 1
fi

attempt=1
max_attempts=60
until mysql -h mariadb -u"${DB_USER}" -p"${DB_PASSWORD}" \
    "${DB_NAME}" -e "SELECT 1" >/dev/null 2>&1; do
    if [ "$attempt" -ge "$max_attempts" ]; then
        echo "MariaDB did not become ready after ${max_attempts} attempts" >&2
        exit 1
    fi
    echo "Waiting for MariaDB (${attempt}/${max_attempts})..."
    sleep 2
    attempt=$((attempt + 1))
done

cd /var/www/html
if [ ! -f wp-config.php ]; then
    if [ ! -f index.php ]; then
        wp core download --allow-root --quiet
    fi
    wp config create \
        --dbname="${DB_NAME}" \
        --dbuser="${DB_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root --quiet
fi

# The WordPress volume may contain a config created with older credentials.
# Keep its database settings aligned with the current environment on startup.
wp config set DB_NAME "$DB_NAME" --type=constant --allow-root --quiet
wp config set DB_USER "$DB_USER" --type=constant --allow-root --quiet
wp config set DB_PASSWORD "$DB_PASSWORD" --type=constant --allow-root --quiet
wp config set DB_HOST "mariadb:3306" --type=constant --allow-root --quiet

if ! wp core is-installed --allow-root >/dev/null 2>&1; then
    wp core install \
        --url="${WP_URL}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --allow-root --quiet
fi

if ! wp user get "$WP_USER" --field=ID --allow-root >/dev/null 2>&1; then
    wp user create "$WP_USER" "$WP_USER_EMAIL" \
        --role=subscriber \
        --user_pass="$WP_USER_PASSWORD" \
        --allow-root --quiet
fi

chown -R www-data:www-data /var/www/html
mkdir -p /run/php
exec php-fpm8.2 -F
