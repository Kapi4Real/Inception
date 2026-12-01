FROM debian:bookworm

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    php8.2-fpm php8.2-mysql php8.2-curl php8.2-gd php8.2-mbstring \
    php8.2-xml php8.2-zip mariadb-client ca-certificates curl wget \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/www/html \
    && sed -i 's|listen = /run/php/php8.2-fpm.sock|listen = 9000|' \
        /etc/php/8.2/fpm/pool.d/www.conf \
    && curl -fsSL https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
        -o /usr/local/bin/wp \
    && chmod 755 /usr/local/bin/wp

COPY ./tools/init.sh /usr/local/bin/wordpress-init.sh
RUN chmod 755 /usr/local/bin/wordpress-init.sh

EXPOSE 9000
CMD ["/usr/local/bin/wordpress-init.sh"]
