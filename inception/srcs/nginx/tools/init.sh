#!/bin/sh
set -eu

if [ -z "${DOMAIN_NAME:-}" ]; then
    echo "DOMAIN_NAME is required" >&2
    exit 1
fi
case "$DOMAIN_NAME" in
    *[!A-Za-z0-9.-]*)
        echo "DOMAIN_NAME contains unsupported characters" >&2
        exit 1
        ;;
esac

mkdir -p /etc/nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/private.key \
    -out /etc/nginx/ssl/certificate.crt \
    -subj "/C=FR/O=42/CN=${DOMAIN_NAME}" >/dev/null 2>&1

envsubst '${DOMAIN_NAME}' \
    < /etc/nginx/nginx.conf.template \
    > /etc/nginx/nginx.conf

exec nginx -g 'daemon off;'
