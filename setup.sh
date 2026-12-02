#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$ROOT_DIR/srcs/.env"
ENV_EXAMPLE="$ROOT_DIR/srcs/.env.example"
USERNAME="$(id -un)"
DATA_DIR="$HOME/data"

set_env_value()
{
    local key="$1"
    local value="$2"

    if grep -q "^${key}=" "$ENV_FILE"; then
        sed -i "s|^${key}=.*|${key}=${value}|" "$ENV_FILE"
    else
        printf '%s=%s\n' "$key" "$value" >> "$ENV_FILE"
    fi
}

setup_project()
{
    mkdir -p "$DATA_DIR/mariadb" "$DATA_DIR/wordpress"

    if [ ! -f "$ENV_FILE" ]; then
        cp "$ENV_EXAMPLE" "$ENV_FILE"
        echo "Created srcs/.env from srcs/.env.example."
    fi

    set_env_value "USER_DATA_PATH" "$DATA_DIR"
    set_env_value "DOMAIN_NAME" "${USERNAME}.42.fr"
    set_env_value "WP_URL" "https://${USERNAME}.42.fr"

    mkdir -p "$ROOT_DIR/secrets"
    migrate_legacy_secret "DB_PASSWORD" "db_password.txt"
    migrate_legacy_secret "DB_ROOT_PASSWORD" "db_root_password.txt"
    migrate_legacy_secret "WP_ADMIN_PASSWORD" "wp_admin_password.txt"
    # Remove passwords left by older versions; credentials now live in ignored secret files.
    sed -i '/^DB_PASSWORD=/d; /^DB_ROOT_PASSWORD=/d; /^WP_ADMIN_PASSWORD=/d' "$ENV_FILE"
    create_secret "db_password.txt"
    create_secret "db_root_password.txt"
    create_secret "wp_admin_password.txt"
    create_secret "wp_user_password.txt"

    echo "Data folders are ready under $DATA_DIR."
    echo "Local passwords are stored in the ignored secrets/ directory."
    echo "Use the 42 login domain ${USERNAME}.42.fr in the VM hosts file."
}

create_secret()
{
    local secret_file="$ROOT_DIR/secrets/$1"
    if [ ! -s "$secret_file" ]; then
        umask 077
        openssl rand -hex 32 > "$secret_file"
    fi
    chmod 600 "$secret_file"
}

migrate_legacy_secret()
{
    local key="$1"
    local secret_file="$ROOT_DIR/secrets/$2"
    local old_value

    old_value="$(sed -n "s/^${key}=//p" "$ENV_FILE" | head -n 1)"
    if [ -n "$old_value" ]; then
        umask 077
        printf '%s' "$old_value" > "$secret_file"
        chmod 600 "$secret_file"
    fi
}

check_env()
{
    local required_keys=(DB_NAME DB_USER WP_TITLE WP_ADMIN WP_ADMIN_EMAIL WP_USER WP_USER_EMAIL DOMAIN_NAME WP_URL USER_DATA_PATH)
    local key
    local value
    local admin_name

    if [ ! -f "$ENV_FILE" ]; then
        echo "Missing srcs/.env. Run 'make setup' first." >&2
        return 1
    fi

    for key in "${required_keys[@]}"; do
        if ! grep -q "^${key}=" "$ENV_FILE"; then
            echo "Missing ${key} in srcs/.env." >&2
            return 1
        fi
        value="$(sed -n "s/^${key}=//p" "$ENV_FILE" | head -n 1)"
        if [ -z "$value" ]; then
            echo "${key} is empty in srcs/.env." >&2
            return 1
        fi
    done

    for key in db_password.txt db_root_password.txt wp_admin_password.txt wp_user_password.txt; do
        if [ ! -s "$ROOT_DIR/secrets/$key" ]; then
            echo "Missing password secret: secrets/$key. Run 'make setup'." >&2
            return 1
        fi
    done

    admin_name="$(sed -n 's/^WP_ADMIN=//p' "$ENV_FILE" | head -n 1)"
    if [[ "${admin_name,,}" == *admin* ]]; then
        echo "WP_ADMIN must not contain the word 'admin' (evaluation rule)." >&2
        return 1
    fi

    if [ "$(sed -n 's/^WP_USER=//p' "$ENV_FILE" | head -n 1)" = "$admin_name" ]; then
        echo "WP_USER must be different from WP_ADMIN." >&2
        return 1
    fi
}

if [ "${1:-}" = "--check-env" ]; then
    check_env
else
    setup_project
fi
