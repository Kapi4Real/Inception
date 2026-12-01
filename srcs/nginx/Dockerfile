FROM debian:bookworm

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    nginx openssl gettext-base ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/nginx/ssl
COPY ./conf/nginx.conf /etc/nginx/nginx.conf.template
COPY ./tools/init.sh /usr/local/bin/nginx-init.sh
RUN chmod 755 /usr/local/bin/nginx-init.sh

EXPOSE 443
CMD ["/usr/local/bin/nginx-init.sh"]
