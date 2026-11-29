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
    chmod 755 "$DATA_DIR/mariadb" "$DATA_DIR/wordpress"

    if [ ! -f "$ENV_FILE" ]; then
        cp "$ENV_EXAMPLE" "$ENV_FILE"
        echo "Created srcs/.env from srcs/.env.example."
    fi

    set_env_value "USER_DATA_PATH" "$DATA_DIR"
    set_env_value "DOMAIN_NAME" "${USERNAME}.42.fr"
    set_env_value "WP_URL" "https://${USERNAME}.42.fr"

    echo "Data folders are ready under $DATA_DIR."
    echo "Set the three passwords in srcs/.env before running make."
    echo "Use the 42 login domain ${USERNAME}.42.fr in the VM hosts file."
}

check_env()
{
    local required_keys=(DB_NAME DB_USER DB_PASSWORD DB_ROOT_PASSWORD WP_TITLE WP_ADMIN WP_ADMIN_PASSWORD WP_ADMIN_EMAIL DOMAIN_NAME WP_URL USER_DATA_PATH)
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

    for key in DB_PASSWORD DB_ROOT_PASSWORD WP_ADMIN_PASSWORD; do
        value="$(sed -n "s/^${key}=//p" "$ENV_FILE" | head -n 1)"
        if [[ "$value" == CHANGE_ME* ]]; then
            echo "Replace the placeholder for ${key} in srcs/.env." >&2
            return 1
        fi
    done

    admin_name="$(sed -n 's/^WP_ADMIN=//p' "$ENV_FILE" | head -n 1)"
    if [[ "${admin_name,,}" == *admin* ]]; then
        echo "WP_ADMIN must not contain the word 'admin' (evaluation rule)." >&2
        return 1
    fi
}

if [ "${1:-}" = "--check-env" ]; then
    check_env
else
    setup_project
fi
