# Developer notes

## Prerequisites

- Docker Engine with Compose V2 (`docker compose`) or Compose V1 (`docker-compose`).
- Git and Make.

## Setup and start

From the repository root:

```sh
make setup
```

This creates `srcs/.env` from `srcs/.env.example` if it does not exist and prepares `$HOME/data/{mariadb,wordpress}`. Set the three password values in `srcs/.env` before the first launch. The file is ignored by Git and must never be committed.

Start the services with:

```sh
make
```

The Makefile builds and starts the MariaDB, WordPress/PHP-FPM, and NGINX containers using `srcs/docker-compose.yml`. Only NGINX publishes port 443. Open `https://<login>.42.fr`; for local testing, map that hostname to the VM address in `/etc/hosts`.

## Useful commands

```sh
make ps       # service status
make logs     # follow service logs
make stop     # stop without removing containers
make down     # remove containers and network
make fclean   # also remove Compose volumes
```

Direct Compose commands must use the environment file and Compose file explicitly:

```sh
docker compose --env-file srcs/.env -f srcs/docker-compose.yml ps
docker compose --env-file srcs/.env -f srcs/docker-compose.yml logs
```

## Persistent data

Compose volumes bind to `$HOME/data/mariadb` and `$HOME/data/wordpress`. `make down` and `make fclean` do not delete these host directories. Remove them manually only when you intentionally want to erase the database and WordPress site.
