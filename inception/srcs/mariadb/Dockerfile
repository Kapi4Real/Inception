FROM debian:bookworm

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    mariadb-server mariadb-client bash \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
COPY ./conf/99-bind.cnf /etc/mysql/mariadb.conf.d/99-bind.cnf
COPY ./tools/init.sh /usr/local/bin/mariadb-init.sh
RUN chmod 755 /usr/local/bin/mariadb-init.sh

EXPOSE 3306
CMD ["/usr/local/bin/mariadb-init.sh"]
